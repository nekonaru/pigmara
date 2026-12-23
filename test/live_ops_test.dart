import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/data/live_ops.dart';
import 'package:pigmara/data/save_game.dart';
import 'package:pigmara/game/game_controller.dart';

void main() {
  test('save file round trip keeps every new field', () {
    final g = SaveGame()
      ..playerName = 'Mara'
      ..avatarIndex = 3
      ..questDay = 20261215
      ..questProgress = {'yarn': 7}
      ..questClaimed = ['pops']
      ..raceStartAt = 123
      ..racePoints = 42
      ..pendingRaceStart = 100
      ..starterPackBought = true
      ..specialDealAt = 999
      ..lastChooseAtLevel = 10
      ..superCharges = 2
      ..cardStars = {'cake': 2}
      ..travelParts = {'tokyo': 1}
      ..tutorialDone = 2;
    final h = SaveGame.decode(g.encode());
    expect(h.playerName, 'Mara');
    expect(h.avatarIndex, 3);
    expect(h.questDay, 20261215);
    expect(h.questProgress['yarn'], 7);
    expect(h.questClaimed, ['pops']);
    expect(h.raceStartAt, 123);
    expect(h.racePoints, 42);
    expect(h.pendingRaceStart, 100);
    expect(h.starterPackBought, true);
    expect(h.specialDealAt, 999);
    expect(h.lastChooseAtLevel, 10);
    expect(h.superCharges, 2);
    expect(h.cardStars['cake'], 2);
    expect(h.travelParts['tokyo'], 1);
    expect(h.tutorialDone, 2);
  });

  test('a damaged save keeps the healthy fields', () {
    final save = SaveGame.fromJson({
      'coins': 'not a number',
      'hearts': 3.7,
      'currentLevel': -5,
      'stars': {'1': 2, 'bad': 1, '2': 'x'},
      'ownedCards': ['cake', 3, 'frog'],
      'playerName': 42,
      'cardStars': {'cake': 'x', 'frog': 2},
    });
    expect(save.coins, 250);
    expect(save.hearts, 3);
    expect(save.currentLevel, 1);
    expect(save.starsByLevel[1], 2);
    expect(save.starsByLevel.containsKey(2), isFalse);
    expect(save.ownedCards, ['cake', 'frog']);
    expect(save.playerName, 'Player');
    expect(save.cardStars['frog'], 2);
  });

  test('quest progress and claiming', () {
    final app = AppState();
    final quests = app.todaysQuests;
    final first = quests[0];
    final second = quests[1];
    app.addQuestProgress(first.id, first.target);
    expect(app.questProgressOf(first.id), first.target);
    expect(app.claimQuest(first.id), isTrue);
    expect(app.save.coins, 250 + first.coins);
    expect(app.questClaimedOf(first.id), isTrue);
    // A second claim does nothing.
    expect(app.claimQuest(first.id), isFalse);
    // An unfinished quest cannot be claimed.
    expect(app.questProgressOf(second.id), 0);
    expect(app.claimQuest(second.id), isFalse);
  });

  test('profile is trimmed and stored', () {
    final app = AppState();
    app.setProfile(name: 'Mara the Chameleon', avatar: 4);
    expect(app.save.playerName, 'Mara the Cha');
    expect(app.save.avatarIndex, 4);
  });

  test('super mode adds a column and doubles coins', () {
    final normal = GameController(1);
    final superMode = GameController(1, superMode: true);
    expect(superMode.cells.length, normal.cells.length + 1);
    expect(superMode.coinReward, normal.coinReward * 2);
  });

  test('travel parts cost coins and stop at three', () {
    final app = AppState()..save.coins = 1000;
    expect(app.buildTravelPart('tokyo', 150), isTrue);
    expect(app.travelPartOf('tokyo'), 1);
    expect(app.save.coins, 850);
    app.buildTravelPart('tokyo', 150);
    app.buildTravelPart('tokyo', 150);
    // Third part pays a completion bonus.
    expect(app.travelPartOf('tokyo'), 3);
    expect(app.save.coins, 1000 - 450 + 100);
    expect(app.buildTravelPart('tokyo', 150), isFalse);
  });

  test('offer pick grants the chosen option once', () {
    final app = AppState()..save.levelsWon = 10;
    expect(app.pickAvailable, isTrue);
    app.claimPick(0);
    expect(app.save.coins, 250 + 200);
    expect(app.pickAvailable, isFalse);
  });

  test('ocean race rivals are deterministic and grow over the event', () {
    const start = 1700000000000;
    final early = raceRivalPoints(start, start + 1000);
    final late = raceRivalPoints(start, start + raceEventDurationMs ~/ 2);
    expect(raceRivalPoints(start, start + 1000), early);
    expect(raceRivalNames.length, early.length);
    for (var i = 0; i < early.length; i++) {
      expect(late[i], greaterThanOrEqualTo(early[i]));
    }
    expect(raceEventStart(start + 12345), raceEventStart(start + 12345));
  });

  test('a finished race is parked and paid after the event rolls over', () {
    final app = AppState();
    final now = DateTime.now().millisecondsSinceEpoch;
    app.save.raceStartAt = raceEventStart(now) - raceEventDurationMs;
    app.save.racePoints = 77;
    app.raceStandings; // rolls the event over
    expect(app.raceRewardPending, isTrue);
    final rank = app.pendingRaceRank;
    expect(rank, inInclusiveRange(1, 8));
    final before = app.save.coins;
    app.claimRaceReward();
    expect(app.save.coins, greaterThan(before));
    expect(app.save.racePoints, 0);
    expect(app.raceRewardPending, isFalse);
  });
}
