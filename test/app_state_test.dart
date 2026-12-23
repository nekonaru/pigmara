import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/data/achievements.dart';
import 'package:pigmara/core/l10n.dart';
import 'package:pigmara/data/cards.dart';
import 'package:pigmara/data/live_ops.dart';
import 'package:pigmara/data/save_game.dart';
import 'package:pigmara/game/game_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('hearts', () {
    test('one heart regenerates per interval', () {
      final app = AppState();
      app.save.hearts = 1;
      app.save.nextHeartAt = DateTime.now().millisecondsSinceEpoch - 1000;
      app.refreshTimeBasedState();
      expect(app.save.hearts, 2);
      expect(app.save.nextHeartAt, isNotNull);
    });

    test('hearts cap at five and stop the timer', () {
      final app = AppState();
      app.save.hearts = 2;
      app.save.nextHeartAt =
          DateTime.now().millisecondsSinceEpoch -
          AppState.heartInterval.inMilliseconds * 5;
      app.refreshTimeBasedState();
      expect(app.save.hearts, AppState.maxHearts);
      expect(app.save.nextHeartAt, isNull);
    });

    test('spending a heart starts the timer', () {
      final app = AppState();
      expect(app.spendHeart(), isTrue);
      expect(app.save.hearts, AppState.maxHearts - 1);
      expect(app.save.nextHeartAt, isNotNull);
    });

    test('next heart target feeds a live countdown', () {
      final app = AppState();
      expect(app.nextHeartAt, isNull, reason: 'full hearts have no timer');
      app.save.hearts = 2;
      final at = DateTime.now().add(const Duration(minutes: 3));
      app.save.nextHeartAt = at.millisecondsSinceEpoch;
      expect(
        app.nextHeartAt!.millisecondsSinceEpoch,
        at.millisecondsSinceEpoch,
      );
      expect(app.timeToNextHeart, isNotNull);
      expect(app.timeToNextHeart!.inSeconds, inInclusiveRange(170, 180));
    });
  });

  group('daily reward', () {
    test('can be claimed once per day', () {
      final app = AppState();
      final before = app.save.coins;
      expect(app.dailyAvailable, isTrue);
      app.claimDaily();
      expect(app.save.coins, greaterThan(before));
      expect(app.dailyAvailable, isFalse);
      final coins = app.save.coins;
      app.claimDaily();
      expect(app.save.coins, coins);
    });

    test('returns the next day', () {
      final app = AppState();
      app.claimDaily();
      app.save.dailyClaimedAt =
          DateTime.now().millisecondsSinceEpoch - 25 * 60 * 60 * 1000;
      expect(app.dailyAvailable, isTrue);
    });
  });

  group('cards', () {
    test('a standard pack spends a token and adds a card', () {
      final app = AppState();
      app.save.cardToken = 1;
      expect(app.openCardPack(catalog: allCardIds), isTrue);
      expect(app.save.cardToken, 0);
      expect(app.save.ownedCards, hasLength(1));
    });

    test('a premium pack costs coins and adds a rare card', () {
      final app = AppState()..save.coins = 1000;
      expect(app.openCardPack(catalog: allCardIds, premium: true), isTrue);
      expect(app.save.coins, 500);
      final id = app.save.ownedCards.first;
      expect(cardRarity(id), greaterThanOrEqualTo(2));
    });

    test('duplicates become stars', () {
      final app = AppState();
      app.save.ownedCards = List.of(allCardIds);
      app.save.cardToken = 1;
      final coins = app.save.coins;
      expect(app.openCardPack(catalog: allCardIds), isTrue);
      expect(app.save.cardStars.values.reduce((a, b) => a + b), 1);
      expect(app.save.coins, coins + 20);
    });

    test('a premium pack is refused when the collection is complete', () {
      final app = AppState()
        ..save.coins = 1000
        ..save.ownedCards = List.of(allCardIds);
      expect(app.openCardPack(catalog: allCardIds, premium: true), isFalse);
      expect(app.save.coins, 1000);
    });
  });

  group('battle pass', () {
    test('tiers unlock with xp and pay once', () {
      final app = AppState();
      app.save.battlePassXp = 60;
      expect(app.battlePassTier, 2);
      final coins = app.save.coins;
      expect(
        app.claimBattlePassReward(
          1,
          false,
          coins: 50,
          booster: null,
          cardTokens: 0,
        ),
        isTrue,
      );
      expect(app.save.coins, coins + 50);
      expect(
        app.claimBattlePassReward(
          1,
          false,
          coins: 50,
          booster: null,
          cardTokens: 0,
        ),
        isFalse,
      );
      // Premium track is gated.
      expect(
        app.claimBattlePassReward(
          1,
          true,
          coins: 50,
          booster: null,
          cardTokens: 0,
        ),
        isFalse,
      );
      app.buyBattlePassPremium();
      expect(
        app.claimBattlePassReward(
          1,
          true,
          coins: 50,
          booster: null,
          cardTokens: 0,
        ),
        isTrue,
      );
      // A future tier cannot be claimed.
      expect(
        app.claimBattlePassReward(
          9,
          false,
          coins: 50,
          booster: null,
          cardTokens: 0,
        ),
        isFalse,
      );
    });
  });

  group('losing', () {
    test('costs one heart and resets the streak', () {
      final app = AppState();
      app.save.hearts = 3;
      app.save.winningStreak = 4;
      app.loseLevel();
      expect(app.save.hearts, 2);
      expect(app.save.winningStreak, 0);
    });
  });

  group('boosters', () {
    test('buy and consume', () {
      final app = AppState()..save.coins = 250;
      expect(app.buyBooster('addColumn', 250), isTrue);
      expect(app.save.coins, 0);
      expect(app.boosterCount('addColumn'), 4);
      expect(app.consumeBooster('addColumn'), isTrue);
      expect(app.boosterCount('addColumn'), 3);
    });
  });

  group('deals', () {
    test('granting a deal adds everything', () {
      final app = AppState()..save.hearts = 1;
      final coins = app.save.coins;
      final tokens = app.save.cardToken;
      app.grantDeal(starterPack);
      expect(app.save.coins, coins + starterPack.coins);
      expect(app.save.hearts, lessThanOrEqualTo(AppState.maxHearts));
      expect(app.save.cardToken, tokens + starterPack.cardTokens);
      expect(
        app.boosterCount('scissors'),
        3 + starterPack.boosters['scissors']!,
      );
    });
  });

  group('level controller', () {
    test('popping a column unlocks a locked column', () {
      final controller = GameController(5);
      expect(controller.cells.any((c) => c.locked), isTrue);
      final surface = controller.level.surfaces.firstWhere(
        (s) => s.active && !s.isGone,
      );
      final cell = controller.cells.firstWhere((c) => !c.locked);
      cell.yarns.addAll([surface.colorId, surface.colorId]);
      controller.tapSurface(surface.id);
      expect(controller.cells.any((c) => c.locked), isFalse);
      expect(controller.clearedGroups, 1);
    });

    test('scissors collects three strands and reports them', () {
      final controller = GameController(1);
      final before = controller.piecesLeft;
      final outcomes = controller.scissors();
      expect(outcomes, hasLength(3));
      expect(controller.piecesLeft, before - 3);
      expect(
        outcomes.every((o) => o.colorId == outcomes.first.colorId),
        isTrue,
      );
    });

    test('scissors does nothing after the level is over', () {
      final controller = GameController(1)..status = GameStatus.lost;
      final before = controller.piecesLeft;
      expect(controller.scissors(), isEmpty);
      expect(controller.piecesLeft, before);
    });

    test('clear column discards the yarn, it does not return it', () {
      final controller = GameController(1);
      final surface = controller.level.surfaces.firstWhere(
        (s) => s.active && !s.isGone,
      );
      controller.tapSurface(surface.id);
      final left = controller.piecesLeft;
      expect(controller.clearColumn(), isTrue);
      expect(controller.cells.every((c) => c.yarns.isEmpty), isTrue);
      expect(controller.piecesLeft, left);
    });

    test('revive clears the stockroom and adds a column', () {
      final controller = GameController(1);
      final surface = controller.level.surfaces.firstWhere(
        (s) => s.active && !s.isGone,
      );
      controller.tapSurface(surface.id);
      final cells = controller.cells.length;
      controller.status = GameStatus.lost;
      controller.revive();
      expect(controller.status, GameStatus.playing);
      expect(controller.cells, hasLength(cells + 1));
      expect(controller.cells.every((c) => c.yarns.isEmpty), isTrue);
    });
  });

  test('mini pass rewards unlock with xp', () {
    final app = AppState();
    app.save.miniBpXp = 40;
    expect(app.miniBpTier, 2);
    final coins = app.save.coins;
    expect(
      app.claimMiniBpReward(0, coins: 60, booster: null, cardTokens: 0),
      isTrue,
    );
    expect(app.save.coins, coins + 60);
    // Claimed once only.
    expect(
      app.claimMiniBpReward(0, coins: 60, booster: null, cardTokens: 0),
      isFalse,
    );
    // A tier that is not reached yet cannot be claimed.
    expect(
      app.claimMiniBpReward(2, coins: 60, booster: null, cardTokens: 0),
      isFalse,
    );
  });

  test('replaying a cleared level earns no farming rewards', () {
    final app = AppState();
    app.completeLevel(1, 3, 40);
    final coins = app.save.coins;
    final won = app.save.levelsWon;
    final streak = app.save.winningStreak;
    app.completeLevel(1, 3, 40);
    expect(app.save.coins, coins);
    expect(app.save.levelsWon, won);
    expect(app.save.winningStreak, streak);
  });

  test('reset progress restores the defaults', () {
    final app = AppState()
      ..save.coins = 9999
      ..save.currentLevel = 40
      ..save.playerName = 'Mara';
    app.resetProgress();
    expect(app.save.coins, 250);
    expect(app.save.currentLevel, 1);
    expect(app.save.playerName, 'Player');
  });

  test('warns when the save directory is unavailable', () async {
    final app = AppState();
    addTearDown(app.dispose);
    await app.load();
    expect(app.saveWarning, isNotNull);
  });

  test('a clock rollback holds time based rewards', () {
    final app = AppState();
    app.save.lastSeenAt =
        DateTime.now().millisecondsSinceEpoch +
        const Duration(days: 1).inMilliseconds;
    app.refreshTimeBasedState();
    expect(app.clockMovedBack, isTrue);
    expect(app.dailyAvailable, isFalse);
    expect(app.shopFreeCoinAvailable, isFalse);
  });

  test('a new battle pass season resets xp and claims', () {
    final app = AppState();
    final current = app.battlePassSeasonId;
    app.save.battlePassSeason = current - 1;
    app.save.battlePassXp = 120;
    app.save.battlePassClaimed = [0, 1];
    app.save.battlePassPremium = true;
    expect(app.battlePassTier, 1);
    expect(app.save.battlePassXp, 0);
    expect(app.save.battlePassClaimed, isEmpty);
    expect(app.save.battlePassPremium, isFalse);
    expect(app.save.battlePassSeason, current);
  });

  test('the daily puzzle pays once a day', () {
    final app = AppState();
    final level = app.dailyPuzzleLevelNumber;
    expect(level, inInclusiveRange(1, 340));
    expect(app.dailyPuzzleLevelNumber, level, reason: 'stable within a day');
    expect(app.dailyPuzzleAvailable, isTrue);
    expect(app.claimDailyPuzzle(), AppState.dailyPuzzleCoins);
    expect(app.claimDailyPuzzle(), 0);
    expect(app.dailyPuzzleAvailable, isFalse);
  });

  test('achievements track the save', () {
    final save = SaveGame()..levelsWon = 10;
    final ten = achievements.firstWhere((a) => a.id == 'ten-wins');
    expect(ten.isDone(save), isTrue);
    final hundred = achievements.firstWhere((a) => a.id == 'hundred-wins');
    expect(hundred.progressOf(save), 10);
    expect(hundred.isDone(save), isFalse);
  });

  test('the language choice survives a save', () {
    final app = AppState()..setLanguage('id');
    expect(app.save.language, 'id');
    expect(SaveGame.decode(app.save.encode()).language, 'id');
    app.setLanguage('en');
    expect(uiLanguageCode, 'en');
  });

  test('card sets unlock stage themes', () {
    final app = AppState();
    expect(app.isStageThemeUnlocked(0), isFalse);
    app.save.ownedCards = [for (final c in cardSets.first.cards) c.id];
    expect(app.isStageThemeUnlocked(0), isTrue);
    expect(app.isStageThemeUnlocked(1), isFalse);
    app.setStageTheme(1);
    expect(app.save.stageTheme, -1, reason: 'locked themes are refused');
    app.setStageTheme(0);
    expect(app.save.stageTheme, 0);
    expect(SaveGame.decode(app.save.encode()).stageTheme, 0);
    app.setStageTheme(-1);
    expect(app.save.stageTheme, -1);
  });

  test('an old save without lastSeenAt still decodes', () {
    final decoded = SaveGame.decode('{"coins": 42}');
    expect(decoded.coins, 42);
    expect(decoded.lastSeenAt, 0);
  });

  test('a recovered backup replaces the corrupt save', () async {
    final dir = await Directory.systemTemp.createTemp('pigmara_save_test');
    addTearDown(() async {
      // Windows may hold the directory until the last write finishes.
      for (var i = 0; i < 10; i++) {
        try {
          await dir.delete(recursive: true);
          return;
        } catch (_) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
    });
    final main = File('${dir.path}/pigmara_save.json')
      ..writeAsStringSync('{broken');
    final good = SaveGame()..coins = 777;
    File('${main.path}.bak').writeAsStringSync(good.encode());
    final app = AppState(saveDir: dir);
    addTearDown(app.dispose);
    await app.load();
    expect(app.save.coins, 777);
    expect(main.existsSync(), isFalse);
  });
}
