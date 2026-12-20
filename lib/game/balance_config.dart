/// Every tunable number in one place, so balance changes stay consistent
/// between the game screen, the shop and the level generator.
class Balance {
  Balance._();

  // Stockroom.
  static const int baseColumns = 5;
  static const int maxColumns = 8;
  static const int cellCapacity = 3;
  static const int matchCount = 3;

  // Rewards.
  static const List<int> levelTypeCoins = [30, 60, 90];
  static const int starCoins = 10;
  static const int targetCoins = 5;
  static const int superMultiplier = 2;

  // Boosters.
  static const Map<String, int> boosterPrices = {
    'addColumn': 250,
    'clearColumn': 400,
    'scissors': 400,
  };

  // Coin rush.
  static const int coinRushCoin = 1;
  static const int coinRushBombPenalty = 3;
}
