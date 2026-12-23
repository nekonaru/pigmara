import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

import '../core/l10n.dart';
import 'cards.dart';
import 'live_ops.dart';
import 'native_bridge.dart';
import 'save_game.dart';

/// Central game state: economy, progress, settings and persistence.
class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState({Directory? saveDir}) : _saveDirOverride = saveDir;

  final Directory? _saveDirOverride;

  SaveGame save = SaveGame();
  bool loaded = false;

  /// Non null when progress is being written somewhere temporary.
  String? saveWarning;

  File? _file;
  Timer? _heartTimer;
  Future<void> _writeQueue = Future<void>.value();

  static const int maxHearts = 5;
  static const Duration heartInterval = Duration(minutes: 20);

  Future<void> load() async {
    final dir = _saveDirOverride ?? await _resolveSaveDir();
    if (dir == null) {
      saveWarning = 'Progress cannot be saved on this device right now.';
    }
    final base = dir?.path ?? Directory.systemTemp.path;
    _file = File('$base/pigmara_save.json');
    try {
      if (await _file!.exists()) {
        save = SaveGame.decode(await _file!.readAsString());
      } else {
        final backup = File('${_file!.path}.bak');
        if (await backup.exists()) {
          save = SaveGame.decode(await backup.readAsString());
        }
      }
    } catch (_) {
      // A corrupt save falls back to the backup, then to a fresh game. Drop
      // the corrupt file so the next write cannot copy it over the backup.
      try {
        final backup = File('${_file!.path}.bak');
        save = await backup.exists()
            ? SaveGame.decode(await backup.readAsString())
            : SaveGame();
        if (await _file!.exists()) await _file!.delete();
      } catch (_) {
        save = SaveGame();
      }
    }
    refreshTimeBasedState();
    setUiLanguage(save.language);
    _heartTimer?.cancel();
    _heartTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      refreshTimeBasedState();
    });
    WidgetsBinding.instance.addObserver(this);
    loaded = true;
    notifyListeners();
    if (save.musicOn) unawaited(NativeBridge.setMusic(true));
  }

  /// Asks the platform for a persistent directory, with retries.
  Future<Directory?> _resolveSaveDir() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final path = await NativeBridge.saveDirectory();
      if (path != null) return Directory(path);
    }
    return null;
  }

  /// Runs the time based updates (hearts, quest day). The timer calls it too.
  void refreshTimeBasedState() {
    _noteClock();
    final changed = _regenerateHearts();
    _ensureQuestDay();
    if (changed) notifyListeners();
  }

  bool _clockMovedBack = false;

  /// True when the device clock is behind the last run, so time based
  /// rewards are held back.
  bool get clockMovedBack => _clockMovedBack;

  void _noteClock() {
    final now = DateTime.now().millisecondsSinceEpoch;
    // One minute of tolerance for small clock corrections.
    if (save.lastSeenAt > 0 && now < save.lastSeenAt - 60000) {
      _clockMovedBack = true;
    }
    if (now > save.lastSeenAt) save.lastSeenAt = now;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(_save());
    } else if (state == AppLifecycleState.resumed) {
      refreshTimeBasedState();
    }
  }

  Future<void> _save() {
    final file = _file;
    if (file == null) return Future<void>.value();
    // Serialize writes so two saves never share the same temp file.
    _writeQueue = _writeQueue.then((_) async {
      try {
        final tmp = File('${file.path}.tmp');
        await tmp.writeAsString(save.encode(), flush: true);
        if (await file.exists()) {
          await file.copy('${file.path}.bak');
        }
        await tmp.rename(file.path);
      } catch (_) {
        // Losing a write must not crash the game.
      }
    });
    return _writeQueue;
  }

  void _commit() {
    notifyListeners();
    unawaited(_save());
  }

  // ---------------------------------------------------------------- hearts

  bool get heartsFull => save.hearts >= maxHearts;

  DateTime? get nextHeartAt {
    final at = save.nextHeartAt;
    if (heartsFull || at == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(at);
  }

  Duration? get timeToNextHeart {
    final at = nextHeartAt;
    if (at == null) return null;
    final left = at.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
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
    final firstClear = level >= save.currentLevel;
    final previousStars = save.starsByLevel[level] ?? 0;
    if (stars > previousStars) {
      save.totalStars += stars - previousStars;
      save.starsByLevel[level] = stars;
    }
    if (!firstClear) {
      // Replays only add the star difference, never farming rewards.
      _commit();
      return;
    }
    if (level >= save.currentLevel) {
      save.currentLevel = level + 1;
    }
    save.coins += coinReward;
    save.piggyBankCoins += (coinReward * 0.5).round();
    _ensureBattlePassSeason();
    save.battlePassXp += 12;
    save.miniBpXp += 6;
    save.levelsWon++;
    save.winningStreak++;
    if (save.winningStreak > save.maxWinningStreak) {
      save.maxWinningStreak = save.winningStreak;
    }
    if (save.winningStreak % 5 == 0) save.superCharges++;
    if (save.levelsWon % 5 == 0) save.postcards++;
    _ensureRaceEvent();
    save.racePoints += 12 + stars * 4;
    addQuestProgress('levels', 1);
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

  static const int dailyPuzzleCoins = 150;

  /// Today's puzzle level, deterministic from the date.
  int get dailyPuzzleLevelNumber {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final day = start.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return 1 + (day * 37) % 340;
  }

  bool get dailyPuzzleAvailable =>
      save.dailyPuzzleDay != dayStamp(DateTime.now());

  /// Pays the daily puzzle bonus once per day. Returns the coins granted.
  int claimDailyPuzzle() {
    if (!dailyPuzzleAvailable) return 0;
    save.dailyPuzzleDay = dayStamp(DateTime.now());
    save.coins += dailyPuzzleCoins;
    _commit();
    return dailyPuzzleCoins;
  }

  bool get dailyAvailable {
    if (_clockMovedBack) return false;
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

  void buyCardPack() {
    if (!spendCoins(200)) return;
    save.cardToken++;
    _commit();
  }

  // ---------------------------------------------------------------- profile

  void completeOnboarding() {
    save.hasOnboarded = true;
    _commit();
  }

  void setProfile({String? name, int? avatar}) {
    if (name != null && name.trim().isNotEmpty) {
      final runes = name.trim().runes.toList();
      save.playerName = String.fromCharCodes(runes.take(12));
    }
    if (avatar != null) save.avatarIndex = avatar;
    _commit();
  }

  // ---------------------------------------------------------------- quests

  static int dayStamp(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  void _ensureQuestDay() {
    final today = dayStamp(DateTime.now());
    if (save.questDay == today) return;
    save.questDay = today;
    save.questProgress = {};
    save.questClaimed = [];
    unawaited(_save());
  }

  int questProgressOf(String id) {
    _ensureQuestDay();
    return save.questProgress[id] ?? 0;
  }

  List<QuestDef> get todaysQuests {
    _ensureQuestDay();
    return questsForDay(save.questDay);
  }

  bool questClaimedOf(String id) {
    _ensureQuestDay();
    return save.questClaimed.contains(id);
  }

  void addQuestProgress(String id, int amount) {
    _ensureQuestDay();
    save.questProgress[id] = (save.questProgress[id] ?? 0) + amount;
  }

  bool claimQuest(String id) {
    if (_clockMovedBack) return false;
    _ensureQuestDay();
    final def = todaysQuests.where((q) => q.id == id).firstOrNull;
    if (def == null) return false;
    if (save.questClaimed.contains(id)) return false;
    if ((save.questProgress[id] ?? 0) < def.target) return false;
    save.questClaimed = [...save.questClaimed, id];
    save.coins += def.coins;
    _commit();
    return true;
  }

  // ---------------------------------------------------------------- super

  bool get hasSuperCharge => save.superCharges > 0;

  void consumeSuperCharge() {
    if (save.superCharges <= 0) return;
    save.superCharges--;
    _commit();
  }

  // ---------------------------------------------------------------- race

  int get currentRaceStart =>
      raceEventStart(DateTime.now().millisecondsSinceEpoch);

  bool get raceRewardPending => save.pendingRaceStart != 0;

  void _ensureRaceEvent() {
    if (save.raceStartAt == 0) {
      save.raceStartAt = currentRaceStart;
      save.racePoints = 0;
      return;
    }
    if (save.raceStartAt != currentRaceStart) {
      // Park the finished event so its reward survives the new one.
      save.pendingRaceStart = save.raceStartAt;
      save.pendingRacePoints = save.racePoints;
      save.raceStartAt = currentRaceStart;
      save.racePoints = 0;
    }
  }

  /// Standings for the running event: name, points, isPlayer.
  List<({String name, int points, bool isPlayer})> get raceStandings {
    _ensureRaceEvent();
    final now = DateTime.now().millisecondsSinceEpoch;
    final rivals = raceRivalPoints(save.raceStartAt, now);
    final list = <({String name, int points, bool isPlayer})>[
      (name: save.playerName, points: save.racePoints, isPlayer: true),
      for (var i = 0; i < raceRivalNames.length; i++)
        (name: raceRivalNames[i], points: rivals[i], isPlayer: false),
    ];
    list.sort((a, b) => b.points.compareTo(a.points));
    return list;
  }

  int get raceRank => raceStandings.indexWhere((r) => r.isPlayer) + 1;

  /// Rank and reward for the event that just ended.
  int get pendingRaceRank {
    if (!raceRewardPending) return 0;
    final finals = raceRivalPoints(
      save.pendingRaceStart,
      save.pendingRaceStart + raceEventDurationMs,
    );
    var rank = 1 + finals.where((p) => p > save.pendingRacePoints).length;
    return rank;
  }

  void claimRaceReward() {
    if (!raceRewardPending) return;
    final rank = pendingRaceRank;
    final coins = raceRankCoins[(rank - 1).clamp(0, raceRankCoins.length - 1)];
    save.coins += coins;
    save.pendingRaceStart = 0;
    save.pendingRacePoints = 0;
    _commit();
  }

  // ---------------------------------------------------------------- offers

  int get specialDealIndex =>
      (DateTime.now().millisecondsSinceEpoch ~/ dealRotationMs) %
      specialDeals.length;

  Duration get specialDealRemaining {
    final now = DateTime.now().millisecondsSinceEpoch;
    return Duration(milliseconds: dealRotationMs - now % dealRotationMs);
  }

  SpecialDeal get currentSpecialDeal => specialDeals[specialDealIndex];

  bool get specialDealBought =>
      save.specialDealAt ~/ dealRotationMs ==
      DateTime.now().millisecondsSinceEpoch ~/ dealRotationMs;

  bool get pickAvailable =>
      save.levelsWon >= 10 && save.levelsWon - save.lastChooseAtLevel >= 10;

  void claimPick(int index) {
    final option = pickOptions[index];
    save.coins += option.coins;
    if (option.hearts > 0) {
      save.hearts = (save.hearts + option.hearts).clamp(0, maxHearts);
      if (save.hearts >= maxHearts) save.nextHeartAt = null;
    }
    for (final entry in option.boosters.entries) {
      save.boosters[entry.key] = boosterCount(entry.key) + entry.value;
    }
    save.cardToken += option.cardTokens;
    save.lastChooseAtLevel = save.levelsWon;
    _commit();
  }

  void grantDeal(SpecialDeal deal) {
    if (_clockMovedBack) return;
    save.coins += deal.coins;
    if (deal.hearts > 0) {
      save.hearts = (save.hearts + deal.hearts).clamp(0, maxHearts);
      if (save.hearts >= maxHearts) save.nextHeartAt = null;
    }
    for (final entry in deal.boosters.entries) {
      save.boosters[entry.key] = boosterCount(entry.key) + entry.value;
    }
    save.cardToken += deal.cardTokens;
    _commit();
  }

  void markSpecialDealBought() {
    save.specialDealAt = DateTime.now().millisecondsSinceEpoch;
    _commit();
  }

  void markStarterPackBought() {
    save.starterPackBought = true;
    _commit();
  }

  // ---------------------------------------------------------------- cards

  bool openCardPack({List<String> catalog = const [], bool premium = false}) {
    if (catalog.isEmpty) return false;
    if (premium) {
      // A full collection would only pay back a duplicate: refuse instead.
      if (catalog.every(save.ownedCards.contains)) return false;
      if (!spendCoins(500)) return false;
    } else {
      if (save.cardToken <= 0) return false;
      save.cardToken--;
    }
    final missing = catalog.where((c) => !save.ownedCards.contains(c)).toList();
    final pool = premium
        ? missing.where((id) => _rarityOf(id) >= 2).toList()
        : missing;
    if (missing.isNotEmpty && pool.isNotEmpty) {
      pool.shuffle();
      save.ownedCards = [...save.ownedCards, pool.first];
    } else if (missing.isNotEmpty) {
      // Premium pack with no rare card left: take any missing card.
      missing.shuffle();
      save.ownedCards = [...save.ownedCards, missing.first];
    } else {
      // Everything owned: duplicates turn into stars.
      final owned = save.ownedCards.toList()..shuffle();
      final id = owned.first;
      save.cardStars[id] = ((save.cardStars[id] ?? 0) + 1).clamp(0, 3);
      save.coins += 20;
    }
    _commit();
    return true;
  }

  static int _rarityOf(String id) {
    // Rarity lives in cards.dart; a light lookup keeps the save layer clean.
    return cardRarity(id);
  }

  // ---------------------------------------------------------------- travel

  int travelPartOf(String city) => save.travelParts[city] ?? 0;

  bool buildTravelPart(String city, int cost) {
    final part = travelPartOf(city);
    if (part >= 3) return false;
    if (!spendCoins(cost)) return false;
    save.travelParts[city] = part + 1;
    if (part + 1 >= 3) save.coins += 100;
    _commit();
    return true;
  }

  // ---------------------------------------------------------------- tutorial

  void markTutorialDone(int level) {
    if (level <= save.tutorialDone) return;
    save.tutorialDone = level;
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

  void toggleAutoRotate() {
    save.autoRotate = !save.autoRotate;
    _commit();
  }

  void toggleColorblindMode() {
    save.colorblindMode = !save.colorblindMode;
    _commit();
  }

  bool get shopFreeCoinAvailable {
    if (_clockMovedBack) return false;
    final at = save.shopFreeCoinAt;
    if (at == null) return true;
    return dayStamp(DateTime.fromMillisecondsSinceEpoch(at)) !=
        dayStamp(DateTime.now());
  }

  void claimShopFreeCoin() {
    if (!shopFreeCoinAvailable) return;
    save.shopFreeCoinAt = DateTime.now().millisecondsSinceEpoch;
    save.coins += 100;
    _commit();
  }

  bool get ratePromptAvailable {
    if (save.levelsWon < 8) return false;
    if (save.levelsWon - save.rateShownAtLevel < 8) return false;
    final dismissed = save.rateDismissedAt;
    if (dismissed == null) return true;
    return DateTime.now().millisecondsSinceEpoch - dismissed >
        30 * 24 * 60 * 60 * 1000;
  }

  void markRateShown({bool dismissed = false}) {
    save.rateShownAtLevel = save.levelsWon;
    if (dismissed) {
      save.rateDismissedAt = DateTime.now().millisecondsSinceEpoch;
    }
    _commit();
  }

  void enableRemoveAds() {
    save.removeAds = true;
    _commit();
  }

  void buyBattlePassPremium() {
    _ensureBattlePassSeason();
    save.battlePassPremium = true;
    _commit();
  }

  static const Duration battlePassSeasonLength = Duration(days: 30);

  int get battlePassSeasonId =>
      DateTime.now().millisecondsSinceEpoch ~/
      battlePassSeasonLength.inMilliseconds;

  /// Rolls the pass over after each 30 day season.
  void _ensureBattlePassSeason() {
    final id = battlePassSeasonId;
    if (save.battlePassSeason == id) return;
    // First run after an update adopts the season without wiping progress.
    if (save.battlePassSeason != 0) {
      save.battlePassXp = 0;
      save.battlePassClaimed = [];
      save.battlePassPremium = false;
    }
    save.battlePassSeason = id;
  }

  int get battlePassTier {
    _ensureBattlePassSeason();
    return 1 + save.battlePassXp ~/ 50;
  }

  /// Mini Pass: five tiers, 20 XP each, capped.
  int get miniBpTier => (save.miniBpXp ~/ 20).clamp(0, 5);

  bool claimMiniBpReward(
    int tier, {
    required int coins,
    required String? booster,
    required int cardTokens,
  }) {
    if (tier >= miniBpTier) return false;
    if (save.miniBpClaimed.contains(tier)) return false;
    save.miniBpClaimed = [...save.miniBpClaimed, tier];
    save.coins += coins;
    if (booster != null) {
      save.boosters[booster] = boosterCount(booster) + 1;
    }
    save.cardToken += cardTokens;
    _commit();
    return true;
  }

  bool claimBattlePassReward(
    int tier,
    bool premiumTrack, {
    required int coins,
    required String? booster,
    required int cardTokens,
  }) {
    _ensureBattlePassSeason();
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

  /// Stores the level in progress so a system kill does not lose it.
  void setRunState(String? state) {
    if (save.runState == state) return;
    save.runState = state;
    _commit();
  }

  void setLanguage(String value) {
    save.language = value == 'id' ? 'id' : 'en';
    setUiLanguage(save.language);
    _commit();
  }

  /// A stage theme is unlocked by finishing its card set.
  bool isStageThemeUnlocked(int index) {
    if (index < 0 || index >= cardSets.length) return false;
    return cardSets[index].cards.every(
      (card) => save.ownedCards.contains(card.id),
    );
  }

  void setStageTheme(int index) {
    if (index >= 0 && !isStageThemeUnlocked(index)) return;
    save.stageTheme = index.clamp(-1, cardSets.length - 1);
    _commit();
  }

  void resetProgress() {
    save = SaveGame();
    setUiLanguage(save.language);
    unawaited(NativeBridge.setMusic(save.musicOn));
    _commit();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartTimer?.cancel();
    super.dispose();
  }
}
