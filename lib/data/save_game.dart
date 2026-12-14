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

  Map<String, int> boosters = {
    'addColumn': 3,
    'clearColumn': 3,
    'scissors': 3,
  };

  int dailyDayIndex = 0;
  int? dailyClaimedAt;
  bool soundOn = true;
  bool musicOn = true;
  bool vibrateOn = true;
  int battlePassXp = 0;
  bool battlePassPremium = false;
  List<int> battlePassClaimed = [];
  int cardToken = 1;
  List<String> ownedCards = [];
  int postcards = 0;
  int piggyBankCoins = 0;
  int winningStreak = 0;
  int maxWinningStreak = 0;
  bool removeAds = false;
  int levelsWon = 0;
  int totalStars = 0;

  SaveGame copy() => SaveGame.fromJson(toJson());

  Map<String, dynamic> toJson() => {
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
        'cardToken': cardToken,
        'ownedCards': ownedCards,
        'postcards': postcards,
        'piggyBankCoins': piggyBankCoins,
        'winningStreak': winningStreak,
        'maxWinningStreak': maxWinningStreak,
        'removeAds': removeAds,
        'levelsWon': levelsWon,
        'totalStars': totalStars,
      };

  factory SaveGame.fromJson(Map<String, dynamic> json) {
    final g = SaveGame();
    g.coins = (json['coins'] as num?)?.toInt() ?? 250;
    g.hearts = (json['hearts'] as num?)?.toInt() ?? 5;
    g.nextHeartAt = (json['nextHeartAt'] as num?)?.toInt();
    g.currentLevel = (json['currentLevel'] as num?)?.toInt() ?? 1;
    final stars = json['stars'] as Map<String, dynamic>? ?? {};
    g.starsByLevel = stars.map((k, v) => MapEntry(int.parse(k), (v as num).toInt()));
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
    g.cardToken = (json['cardToken'] as num?)?.toInt() ?? 1;
    g.ownedCards = (json['ownedCards'] as List?)?.cast<String>() ?? [];
    g.postcards = (json['postcards'] as num?)?.toInt() ?? 0;
    g.piggyBankCoins = (json['piggyBankCoins'] as num?)?.toInt() ?? 0;
    g.winningStreak = (json['winningStreak'] as num?)?.toInt() ?? 0;
    g.maxWinningStreak = (json['maxWinningStreak'] as num?)?.toInt() ?? 0;
    g.removeAds = json['removeAds'] as bool? ?? false;
    g.levelsWon = (json['levelsWon'] as num?)?.toInt() ?? 0;
    g.totalStars = (json['totalStars'] as num?)?.toInt() ?? 0;
    return g;
  }

  String encode() => jsonEncode(toJson());

  static SaveGame decode(String source) =>
      SaveGame.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
