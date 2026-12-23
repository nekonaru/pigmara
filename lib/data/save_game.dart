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
  int battlePassSeason = 0;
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
  int pendingRaceStart = 0;
  int pendingRacePoints = 0;

  // Rotating shop offers.
  bool starterPackBought = false;
  int specialDealAt = 0;
  int lastChooseAtLevel = 0;

  // Tutorial progress: 0 means show level 1 teaching.
  int tutorialDone = 0;

  bool hasOnboarded = false;
  bool autoRotate = true;
  bool colorblindMode = false;
  int? shopFreeCoinAt;
  int lastSeenAt = 0;

  /// A level in progress, serialized by the game controller.
  String? runState;

  /// Day stamp of the last completed daily puzzle.
  int dailyPuzzleDay = 0;

  /// UI language, 'en' or 'id'.
  String language = 'en';

  /// Chosen stage theme, -1 means automatic by level.
  int stageTheme = -1;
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
    'battlePassSeason': battlePassSeason,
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
    'pendingRaceStart': pendingRaceStart,
    'pendingRacePoints': pendingRacePoints,
    'starterPackBought': starterPackBought,
    'specialDealAt': specialDealAt,
    'lastChooseAtLevel': lastChooseAtLevel,
    'tutorialDone': tutorialDone,
    'hasOnboarded': hasOnboarded,
    'autoRotate': autoRotate,
    'colorblindMode': colorblindMode,
    'shopFreeCoinAt': shopFreeCoinAt,
    'lastSeenAt': lastSeenAt,
    'runState': runState,
    'dailyPuzzleDay': dailyPuzzleDay,
    'language': language,
    'stageTheme': stageTheme,
    'rateShownAtLevel': rateShownAtLevel,
    'rateDismissedAt': rateDismissedAt,
  };

  /// Tolerant decoder: one damaged field falls back to its default instead of
  /// discarding the whole save.
  factory SaveGame.fromJson(Map<String, dynamic> json) {
    final g = SaveGame();

    int asInt(String key, int fallback) {
      final v = json[key];
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    int? asNullableInt(String key) {
      final v = json[key];
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v);
      return null;
    }

    bool asBool(String key, bool fallback) {
      final v = json[key];
      return v is bool ? v : fallback;
    }

    String asString(String key, String fallback) {
      final v = json[key];
      return v is String && v.isNotEmpty ? v : fallback;
    }

    List<T> asList<T>(String key) {
      final v = json[key];
      if (v is List) return v.whereType<T>().toList();
      return <T>[];
    }

    Map<String, int> asIntMap(String key) {
      final v = json[key];
      if (v is! Map) return {};
      final out = <String, int>{};
      v.forEach((k, value) {
        if (value is num) out['$k'] = value.toInt();
      });
      return out;
    }

    g.coins = asInt('coins', 250).clamp(0, 999999999);
    g.hearts = asInt('hearts', 5).clamp(0, 5);
    g.nextHeartAt = asNullableInt('nextHeartAt');
    g.currentLevel = asInt('currentLevel', 1).clamp(1, 341);
    final stars = json['stars'];
    if (stars is Map) {
      stars.forEach((k, value) {
        final level = int.tryParse('$k');
        if (level != null && value is num) {
          g.starsByLevel[level] = value.toInt().clamp(0, 3);
        }
      });
    }
    final boost = json['boosters'];
    if (boost is Map) {
      boost.forEach((k, value) {
        if (value is num) g.boosters['$k'] = value.toInt().clamp(0, 999);
      });
    }
    g.dailyDayIndex = asInt('dailyDayIndex', 0);
    g.dailyClaimedAt = asNullableInt('dailyClaimedAt');
    g.soundOn = asBool('soundOn', true);
    g.musicOn = asBool('musicOn', true);
    g.vibrateOn = asBool('vibrateOn', true);
    g.battlePassXp = asInt('battlePassXp', 0).clamp(0, 999999);
    g.battlePassSeason = asInt('battlePassSeason', 0);
    g.battlePassPremium = asBool('battlePassPremium', false);
    g.battlePassClaimed = asList<int>('battlePassClaimed');
    g.miniBpXp = asInt('miniBpXp', 0).clamp(0, 999999);
    g.miniBpClaimed = asList<int>('miniBpClaimed');
    g.cardToken = asInt('cardToken', 1).clamp(0, 9999);
    g.ownedCards = asList<String>('ownedCards');
    g.cardStars = asIntMap('cardStars');
    g.postcards = asInt('postcards', 0).clamp(0, 9999);
    g.travelParts = asIntMap('travelParts');
    g.piggyBankCoins = asInt('piggyBankCoins', 0).clamp(0, 999999999);
    g.winningStreak = asInt('winningStreak', 0).clamp(0, 99999);
    g.maxWinningStreak = asInt('maxWinningStreak', 0).clamp(0, 99999);
    g.superCharges = asInt('superCharges', 0).clamp(0, 99);
    g.removeAds = asBool('removeAds', false);
    g.levelsWon = asInt('levelsWon', 0).clamp(0, 999999);
    g.totalStars = asInt('totalStars', 0).clamp(0, 999999);
    g.playerName = asString('playerName', 'Player');
    g.avatarIndex = asInt('avatarIndex', 0).clamp(0, 9);
    g.questDay = asInt('questDay', 0);
    g.questProgress = asIntMap('questProgress');
    g.questClaimed = asList<String>('questClaimed');
    g.raceStartAt = asInt('raceStartAt', 0);
    g.racePoints = asInt('racePoints', 0).clamp(0, 999999);
    g.pendingRaceStart = asInt('pendingRaceStart', 0);
    g.pendingRacePoints = asInt('pendingRacePoints', 0);
    g.starterPackBought = asBool('starterPackBought', false);
    g.specialDealAt = asInt('specialDealAt', 0);
    g.lastChooseAtLevel = asInt('lastChooseAtLevel', 0).clamp(0, 999999);
    g.tutorialDone = asInt('tutorialDone', 0).clamp(0, 3);
    g.hasOnboarded = asBool('hasOnboarded', false);
    g.autoRotate = asBool('autoRotate', true);
    g.colorblindMode = asBool('colorblindMode', false);
    g.shopFreeCoinAt = asNullableInt('shopFreeCoinAt');
    g.lastSeenAt = asInt('lastSeenAt', 0);
    final run = json['runState'];
    g.runState = run is String && run.isNotEmpty ? run : null;
    g.dailyPuzzleDay = asInt('dailyPuzzleDay', 0);
    g.language = asString('language', 'en') == 'id' ? 'id' : 'en';
    g.stageTheme = asInt('stageTheme', -1).clamp(-1, 3);
    g.rateShownAtLevel = asInt('rateShownAtLevel', 0).clamp(0, 999999);
    g.rateDismissedAt = asNullableInt('rateDismissedAt');
    return g;
  }

  String encode() => jsonEncode(toJson());

  static SaveGame decode(String source) =>
      SaveGame.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
