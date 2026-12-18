import 'dart:convert';

/// Everything the player keeps between sessions.
class SaveGame {
  SaveGame();

  int coins = 250;
  int hearts = 5;

  /// Milliseconds since epoch when the next heart is due.
  int? nextHeartAt;
  int currentLevel = 1;
  Map<int, int> starsByLevel = {};

  Map<String, int> boosters = {'addColumn': 3, 'clearColumn': 3, 'scissors': 3};

  int dailyDayIndex = 0;
  int? dailyClaimedAt;
  bool soundOn = true;
  bool musicOn = true;
  bool vibrateOn = true;
  int battlePassXp = 0;
  bool battlePassPremium = false;
  List<int> battlePassClaimed = [];
  int miniBpXp = 0;
  List<int> miniBpClaimed = [];
  int cardToken = 1;
  List<String> ownedCards = [];
  Map<String, int> cardStars = {};
  int postcards = 0;
  Map<String, int> travelParts = {};
  int piggyBankCoins = 0;
  int winningStreak = 0;
  int maxWinningStreak = 0;
  int superCharges = 0;
  bool removeAds = false;
  int levelsWon = 0;
  int totalStars = 0;

  // Profile.
  String playerName = 'Player';
  int avatarIndex = 0;

  // Daily quests.
  int questDay = 0;
  Map<String, int> questProgress = {};
  List<String> questClaimed = [];

  // Ocean Race event.
  int raceStartAt = 0;
  int racePoints = 0;
  int raceSettledAt = 0;

  // Rotating shop offers.
  bool starterPackBought = false;
  int specialDealAt = 0;
  int lastChooseAtLevel = 0;

  // Tutorial progress: 0 means show level 1 teaching.
  int tutorialDone = 0;

  bool hasOnboarded = false;
  bool autoRotate = true;
  int? shopFreeCoinAt;
  int rateShownAtLevel = 0;
  int? rateDismissedAt;

  static const int schemaVersion = 3;

  SaveGame copy() => SaveGame.fromJson(toJson());

  Map<String, dynamic> toJson() => {
    'schema': schemaVersion,
    'coins': coins,
    'hearts': hearts,
    'nextHeartAt': nextHeartAt,
    'currentLevel': currentLevel,
    'stars': starsByLevel.map((k, v) => MapEntry(k.toString(), v)),
    'boosters': boosters,
    'dailyDayIndex': dailyDayIndex,
    'dailyClaimedAt': dailyClaimedAt,
    'soundOn': soundOn,
    'musicOn': musicOn,
    'vibrateOn': vibrateOn,
    'battlePassXp': battlePassXp,
    'battlePassPremium': battlePassPremium,
    'battlePassClaimed': battlePassClaimed,
    'miniBpXp': miniBpXp,
    'miniBpClaimed': miniBpClaimed,
    'cardToken': cardToken,
    'ownedCards': ownedCards,
    'cardStars': cardStars,
    'postcards': postcards,
    'travelParts': travelParts,
    'piggyBankCoins': piggyBankCoins,
    'winningStreak': winningStreak,
    'maxWinningStreak': maxWinningStreak,
    'superCharges': superCharges,
    'removeAds': removeAds,
    'levelsWon': levelsWon,
    'totalStars': totalStars,
    'playerName': playerName,
    'avatarIndex': avatarIndex,
    'questDay': questDay,
    'questProgress': questProgress,
    'questClaimed': questClaimed,
    'raceStartAt': raceStartAt,
    'racePoints': racePoints,
    'raceSettledAt': raceSettledAt,
    'starterPackBought': starterPackBought,
    'specialDealAt': specialDealAt,
    'lastChooseAtLevel': lastChooseAtLevel,
    'tutorialDone': tutorialDone,
    'hasOnboarded': hasOnboarded,
    'autoRotate': autoRotate,
    'shopFreeCoinAt': shopFreeCoinAt,
    'rateShownAtLevel': rateShownAtLevel,
    'rateDismissedAt': rateDismissedAt,
  };

  factory SaveGame.fromJson(Map<String, dynamic> json) {
    final g = SaveGame();
    g.coins = (json['coins'] as num?)?.toInt() ?? 250;
    g.hearts = (json['hearts'] as num?)?.toInt() ?? 5;
    g.nextHeartAt = (json['nextHeartAt'] as num?)?.toInt();
    g.currentLevel = (json['currentLevel'] as num?)?.toInt() ?? 1;
    final stars = json['stars'] as Map<String, dynamic>? ?? {};
    g.starsByLevel = stars.map(
      (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
    );
    final boost = json['boosters'] as Map<String, dynamic>? ?? {};
    for (final entry in boost.entries) {
      g.boosters[entry.key] = (entry.value as num).toInt();
    }
    g.dailyDayIndex = (json['dailyDayIndex'] as num?)?.toInt() ?? 0;
    g.dailyClaimedAt = (json['dailyClaimedAt'] as num?)?.toInt();
    g.soundOn = json['soundOn'] as bool? ?? true;
    g.musicOn = json['musicOn'] as bool? ?? true;
    g.vibrateOn = json['vibrateOn'] as bool? ?? true;
    g.battlePassXp = (json['battlePassXp'] as num?)?.toInt() ?? 0;
    g.battlePassPremium = json['battlePassPremium'] as bool? ?? false;
    g.battlePassClaimed =
        (json['battlePassClaimed'] as List?)?.cast<int>() ?? [];
    g.miniBpXp = (json['miniBpXp'] as num?)?.toInt() ?? 0;
    g.miniBpClaimed = (json['miniBpClaimed'] as List?)?.cast<int>() ?? [];
    g.cardToken = (json['cardToken'] as num?)?.toInt() ?? 1;
    g.ownedCards = (json['ownedCards'] as List?)?.cast<String>() ?? [];
    final starsMap = json['cardStars'] as Map<String, dynamic>? ?? {};
    g.cardStars = starsMap.map((k, v) => MapEntry(k, (v as num).toInt()));
    g.postcards = (json['postcards'] as num?)?.toInt() ?? 0;
    final parts = json['travelParts'] as Map<String, dynamic>? ?? {};
    g.travelParts = parts.map((k, v) => MapEntry(k, (v as num).toInt()));
    g.piggyBankCoins = (json['piggyBankCoins'] as num?)?.toInt() ?? 0;
    g.winningStreak = (json['winningStreak'] as num?)?.toInt() ?? 0;
    g.maxWinningStreak = (json['maxWinningStreak'] as num?)?.toInt() ?? 0;
    g.superCharges = (json['superCharges'] as num?)?.toInt() ?? 0;
    g.removeAds = json['removeAds'] as bool? ?? false;
    g.levelsWon = (json['levelsWon'] as num?)?.toInt() ?? 0;
    g.totalStars = (json['totalStars'] as num?)?.toInt() ?? 0;
    g.playerName = json['playerName'] as String? ?? 'Player';
    g.avatarIndex = (json['avatarIndex'] as num?)?.toInt() ?? 0;
    g.questDay = (json['questDay'] as num?)?.toInt() ?? 0;
    final progress = json['questProgress'] as Map<String, dynamic>? ?? {};
    g.questProgress = progress.map((k, v) => MapEntry(k, (v as num).toInt()));
    g.questClaimed = (json['questClaimed'] as List?)?.cast<String>() ?? [];
    g.raceStartAt = (json['raceStartAt'] as num?)?.toInt() ?? 0;
    g.racePoints = (json['racePoints'] as num?)?.toInt() ?? 0;
    g.raceSettledAt = (json['raceSettledAt'] as num?)?.toInt() ?? 0;
    g.starterPackBought = json['starterPackBought'] as bool? ?? false;
    g.specialDealAt = (json['specialDealAt'] as num?)?.toInt() ?? 0;
    g.lastChooseAtLevel = (json['lastChooseAtLevel'] as num?)?.toInt() ?? 0;
    g.tutorialDone = (json['tutorialDone'] as num?)?.toInt() ?? 0;
    g.hasOnboarded = json['hasOnboarded'] as bool? ?? false;
    g.autoRotate = json['autoRotate'] as bool? ?? true;
    g.shopFreeCoinAt = (json['shopFreeCoinAt'] as num?)?.toInt();
    g.rateShownAtLevel = (json['rateShownAtLevel'] as num?)?.toInt() ?? 0;
    g.rateDismissedAt = (json['rateDismissedAt'] as num?)?.toInt();
    return g;
  }

  String encode() => jsonEncode(toJson());

  static SaveGame decode(String source) =>
      SaveGame.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
