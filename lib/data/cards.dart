/// Collectible card catalog used by the Cards screen.
class GameCard {
  const GameCard({
    required this.id,
    required this.name,
    required this.colorId,
    required this.rarity,
  });

  final String id;
  final String name;
  final int colorId;
  final int rarity;
}

class CardSet {
  const CardSet({required this.name, required this.cards});

  final String name;
  final List<GameCard> cards;
}

const List<CardSet> cardSets = [
  CardSet(
    name: 'Cozy Kitchen',
    cards: [
      GameCard(id: 'cake', name: 'Berry Cake', colorId: 14, rarity: 1),
      GameCard(id: 'toast', name: 'Honey Toast', colorId: 2, rarity: 1),
      GameCard(id: 'donut', name: 'Mint Donut', colorId: 6, rarity: 2),
      GameCard(id: 'bear', name: 'Cocoa Bear', colorId: 16, rarity: 2),
      GameCard(id: 'tart', name: 'Lemon Tart', colorId: 3, rarity: 2),
      GameCard(id: 'jam', name: 'Berry Jam', colorId: 15, rarity: 3),
    ],
  ),
  CardSet(
    name: 'Garden Friends',
    cards: [
      GameCard(id: 'bunny', name: 'Daisy Bunny', colorId: 18, rarity: 1),
      GameCard(id: 'mush', name: 'Mushroom Pal', colorId: 0, rarity: 1),
      GameCard(id: 'cat', name: 'Flower Cat', colorId: 13, rarity: 2),
      GameCard(id: 'sheep', name: 'Cloud Sheep', colorId: 9, rarity: 2),
      GameCard(id: 'duck', name: 'Star Duck', colorId: 3, rarity: 2),
      GameCard(id: 'frog', name: 'Leaf Frog', colorId: 5, rarity: 3),
    ],
  ),
  CardSet(
    name: 'Ocean Treasures',
    cards: [
      GameCard(id: 'shell', name: 'Pearl Shell', colorId: 14, rarity: 1),
      GameCard(id: 'fish', name: 'Coral Fish', colorId: 1, rarity: 1),
      GameCard(id: 'jelly', name: 'Bubble Jelly', colorId: 8, rarity: 2),
      GameCard(id: 'seastar', name: 'Lagoon Star', colorId: 7, rarity: 2),
      GameCard(id: 'glass', name: 'Sea Glass', colorId: 6, rarity: 2),
      GameCard(id: 'tide', name: 'Tide Heart', colorId: 10, rarity: 3),
    ],
  ),
  CardSet(
    name: 'Travel Memories',
    cards: [
      GameCard(id: 'tokyo', name: 'Tokyo Bloom', colorId: 13, rarity: 1),
      GameCard(id: 'paris', name: 'Paris Light', colorId: 3, rarity: 1),
      GameCard(id: 'london', name: 'London Rain', colorId: 9, rarity: 2),
      GameCard(id: 'newyork', name: 'New York Beat', colorId: 0, rarity: 2),
      GameCard(id: 'sydney', name: 'Sydney Wave', colorId: 8, rarity: 2),
      GameCard(
        id: 'shanghai',
        name: 'Shanghai Lantern',
        colorId: 15,
        rarity: 3,
      ),
    ],
  ),
];

List<String> get allCardIds => [
  for (final set in cardSets)
    for (final card in set.cards) card.id,
];

GameCard? cardById(String id) {
  for (final set in cardSets) {
    for (final card in set.cards) {
      if (card.id == id) return card;
    }
  }
  return null;
}

int cardRarity(String id) => cardById(id)?.rarity ?? 1;
