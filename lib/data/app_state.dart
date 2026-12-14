import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'native_bridge.dart';
import 'save_game.dart';

/// Central game state: economy, progress, settings and persistence.
class AppState extends ChangeNotifier {
  AppState();

  SaveGame save = SaveGame();
  bool loaded = false;
  File? _file;
  Timer? _heartTimer;

  static const int maxHearts = 5;
  static const Duration heartInterval = Duration(minutes: 20);

  Future<void> load() async {
    final dir = await NativeBridge.saveDirectory();
    final base = dir ?? Directory.systemTemp.path;
    _file = File('$base/pigmara_save.json');
    try {
      if (await _file!.exists()) {
        save = SaveGame.decode(await _file!.readAsString());
      }
    } catch (_) {
      save = SaveGame();
    }
    _regenerateHearts();
    _heartTimer?.cancel();
    _heartTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_regenerateHearts()) notifyListeners();
    });
    loaded = true;
    notifyListeners();
    if (save.musicOn) unawaited(NativeBridge.setMusic(true));
  }

  Future<void> _save() async {
    try {
      await _file?.writeAsString(save.encode());
    } catch (_) {
      // Losing a write must not crash the game.
    }
  }

  void _commit() {
    notifyListeners();
    unawaited(_save());
  }

  // ---------------------------------------------------------------- hearts

  bool get heartsFull => save.hearts >= maxHearts;

  Duration? get timeToNextHeart {
    final at = save.nextHeartAt;
    if (heartsFull || at == null) return null;
    final left = at - DateTime.now().millisecondsSinceEpoch;
    return left <= 0 ? Duration.zero : Duration(milliseconds: left);
  }

  bool _regenerateHearts() {
    var changed = false;
    if (save.hearts >= maxHearts) {
      if (save.nextHeartAt != null) {
        save.nextHeartAt = null;
        changed = true;
      }
      return changed;
    }
    var at = save.nextHeartAt;
    if (at == null) {
      at = DateTime.now().add(heartInterval).millisecondsSinceEpoch;
      save.nextHeartAt = at;
      changed = true;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    while (save.hearts < maxHearts && now >= at!) {
      save.hearts++;
      at = at + heartInterval.inMilliseconds;
      changed = true;
    }
    save.nextHeartAt = save.hearts >= maxHearts ? null : at;
    return changed;
  }

  bool spendHeart() {
    if (save.hearts <= 0) return false;
    save.hearts--;
    if (save.nextHeartAt == null && save.hearts < maxHearts) {
      save.nextHeartAt = DateTime.now()
          .add(heartInterval)
          .millisecondsSinceEpoch;
    }
    _commit();
    return true;
  }

  void refillHearts() {
    save.hearts = maxHearts;
    save.nextHeartAt = null;
    _commit();
  }

  // ---------------------------------------------------------------- economy

  void addCoins(int amount) {
    if (amount == 0) return;
    save.coins = (save.coins + amount).clamp(0, 999999999);
    _commit();
  }

  bool spendCoins(int amount) {
    if (save.coins < amount) return false;
    save.coins -= amount;
    _commit();
    return true;
  }

  // ---------------------------------------------------------------- levels

  bool isLevelUnlocked(int level) => level <= save.currentLevel;

  void completeLevel(int level, int stars, int coinReward) {
    final previousStars = save.starsByLevel[level] ?? 0;
    if (stars > previousStars) {
      save.totalStars += stars - previousStars;
      save.starsByLevel[level] = stars;
    }
    if (level >= save.currentLevel) {
      save.currentLevel = level + 1;
    }
    save.coins += coinReward;
    save.piggyBankCoins += (coinReward * 0.5).round();
    save.battlePassXp += 12;
    save.levelsWon++;
    save.winningStreak++;
    if (save.winningStreak > save.maxWinningStreak) {
      save.maxWinningStreak = save.winningStreak;
    }
    if (save.levelsWon % 5 == 0) save.postcards++;
    if (save.removeAds) {
      // No double reward, but keep the ad flag stable.
    }
    _commit();
  }

  void loseLevel() {
    save.winningStreak = 0;
    spendHeart();
  }

  // ---------------------------------------------------------------- boosters

  int boosterCount(String type) => save.boosters[type] ?? 0;

  bool consumeBooster(String type) {
    final count = boosterCount(type);
    if (count <= 0) return false;
    save.boosters[type] = count - 1;
    _commit();
    return true;
  }

  void addBooster(String type, [int amount = 1]) {
    save.boosters[type] = boosterCount(type) + amount;
    _commit();
  }

  bool buyBooster(String type, int price) {
    if (save.coins < price) return false;
    save.coins -= price;
    save.boosters[type] = boosterCount(type) + 1;
    _commit();
    return true;
  }

  // ---------------------------------------------------------------- daily

  bool get dailyAvailable {
    final last = save.dailyClaimedAt;
    if (last == null) return true;
    final lastDate = DateTime.fromMillisecondsSinceEpoch(last);
    final now = DateTime.now();
    return !(lastDate.year == now.year &&
        lastDate.month == now.month &&
        lastDate.day == now.day);
  }

  static const List<Map<String, Object>> dailyRewards = [
    {'coins': 50},
    {'booster': 'scissors', 'amount': 1},
    {'coins': 100},
    {'cardToken': 1},
    {'coins': 150},
    {'booster': 'addColumn', 'amount': 1},
    {'coins': 300, 'cardToken': 1},
  ];

  Map<String, Object> get todaysDailyReward =>
      dailyRewards[save.dailyDayIndex % dailyRewards.length];

  void claimDaily() {
    if (!dailyAvailable) return;
    final reward = todaysDailyReward;
    if (reward['coins'] != null) save.coins += reward['coins']! as int;
    if (reward['booster'] != null) {
      final type = reward['booster']! as String;
      save.boosters[type] = boosterCount(type) + (reward['amount']! as int);
    }
    if (reward['cardToken'] != null) {
      save.cardToken += reward['cardToken']! as int;
    }
    save.dailyClaimedAt = DateTime.now().millisecondsSinceEpoch;
    save.dailyDayIndex = (save.dailyDayIndex + 1) % dailyRewards.length;
    _commit();
  }

  // ---------------------------------------------------------------- cards

  bool openCardPack({List<String> catalog = const []}) {
    if (save.cardToken <= 0 || catalog.isEmpty) return false;
    save.cardToken--;
    final missing = catalog.where((c) => !save.ownedCards.contains(c)).toList();
    if (missing.isEmpty) {
      save.coins += 50;
    } else {
      missing.shuffle();
      save.ownedCards = [...save.ownedCards, missing.first];
    }
    _commit();
    return true;
  }

  void buyCardPack() {
    if (!spendCoins(200)) return;
    save.cardToken++;
    _commit();
  }

  // ---------------------------------------------------------------- misc

  void breakPiggyBank() {
    if (save.piggyBankCoins <= 0) return;
    save.coins += save.piggyBankCoins;
    save.piggyBankCoins = 0;
    _commit();
  }

  void toggleSound() {
    save.soundOn = !save.soundOn;
    _commit();
  }

  void toggleMusic() {
    save.musicOn = !save.musicOn;
    NativeBridge.setMusic(save.musicOn);
    _commit();
  }

  void toggleVibrate() {
    save.vibrateOn = !save.vibrateOn;
    _commit();
  }

  void enableRemoveAds() {
    save.removeAds = true;
    _commit();
  }

  void buyBattlePassPremium() {
    save.battlePassPremium = true;
    _commit();
  }

  int get battlePassTier => 1 + save.battlePassXp ~/ 50;

  bool claimBattlePassReward(
    int tier,
    bool premiumTrack, {
    required int coins,
    required String? booster,
    required int cardTokens,
  }) {
    final key = tier * 2 + (premiumTrack ? 1 : 0);
    if (save.battlePassClaimed.contains(key)) return false;
    if (tier > battlePassTier) return false;
    if (premiumTrack && !save.battlePassPremium) return false;
    save.battlePassClaimed = [...save.battlePassClaimed, key];
    save.coins += coins;
    if (booster != null) {
      save.boosters[booster] = boosterCount(booster) + 1;
    }
    save.cardToken += cardTokens;
    _commit();
    return true;
  }

  void resetProgress() {
    save = SaveGame();
    _commit();
  }

  @override
  void dispose() {
    _heartTimer?.cancel();
    super.dispose();
  }
}
