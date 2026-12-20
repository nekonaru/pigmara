import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Daily quest definitions (the Flower Quest board of Pigmara).
class QuestDef {
  const QuestDef({
    required this.id,
    required this.title,
    required this.target,
    required this.coins,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final int target;
  final int coins;
  final IconData icon;
  final Color color;
}

const List<QuestDef> questPool = [
  QuestDef(
    id: 'levels',
    title: 'Clear 3 levels',
    target: 3,
    coins: 60,
    icon: Icons.check_circle_rounded,
    color: Color(0xFF57C99B),
  ),
  QuestDef(
    id: 'yarn',
    title: 'Collect 40 yarn strands',
    target: 40,
    coins: 50,
    icon: Icons.gesture_rounded,
    color: Color(0xFF5FA8F5),
  ),
  QuestDef(
    id: 'pops',
    title: 'Pop 8 columns',
    target: 8,
    coins: 50,
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFFFB648),
  ),
  QuestDef(
    id: 'boosters',
    title: 'Use 2 boosters',
    target: 2,
    coins: 40,
    icon: Icons.bolt_rounded,
    color: Color(0xFFB79CF7),
  ),
  QuestDef(
    id: 'stars',
    title: 'Earn 6 stars',
    target: 6,
    coins: 60,
    icon: Icons.star_rounded,
    color: Color(0xFFF26A8D),
  ),
];

/// Three quests per day, stable for a given day stamp.
List<QuestDef> questsForDay(int dayStamp) {
  final rng = math.Random(dayStamp);
  final pool = List<QuestDef>.of(questPool)..shuffle(rng);
  return pool.take(3).toList();
}

/// Kept for older references.
const List<QuestDef> dailyQuestDefs = questPool;

/// Player avatar choices, one wool color plus one symbol.
class AvatarStyle {
  const AvatarStyle(this.colorId, this.icon);

  final int colorId;
  final IconData icon;
}

const List<AvatarStyle> avatarStyles = [
  AvatarStyle(0, Icons.pets_rounded),
  AvatarStyle(2, Icons.star_rounded),
  AvatarStyle(5, Icons.emoji_nature_rounded),
  AvatarStyle(8, Icons.auto_awesome_rounded),
  AvatarStyle(10, Icons.sports_esports_rounded),
  AvatarStyle(12, Icons.local_florist_rounded),
  AvatarStyle(14, Icons.favorite_rounded),
  AvatarStyle(16, Icons.face_rounded),
  AvatarStyle(7, Icons.water_drop_rounded),
  AvatarStyle(3, Icons.wb_sunny_rounded),
];

/// One of the three free picks offered every ten cleared levels.
class PickOption {
  const PickOption({
    required this.title,
    required this.icon,
    this.coins = 0,
    this.hearts = 0,
    this.boosters = const {},
    this.cardTokens = 0,
  });

  final String title;
  final IconData icon;
  final int coins;
  final int hearts;
  final Map<String, int> boosters;
  final int cardTokens;
}

const List<PickOption> pickOptions = [
  PickOption(
    title: '200 coins',
    icon: Icons.monetization_on_rounded,
    coins: 200,
  ),
  PickOption(title: '2 card tokens', icon: Icons.style_rounded, cardTokens: 2),
  PickOption(title: '5 hearts', icon: Icons.favorite_rounded, hearts: 5),
];

/// A rotating shop bundle.
class SpecialDeal {
  const SpecialDeal({
    required this.title,
    required this.blurb,
    required this.price,
    required this.coins,
    required this.hearts,
    required this.boosters,
    required this.cardTokens,
  });

  final String title;
  final String blurb;
  final String price;
  final int coins;
  final int hearts;
  final Map<String, int> boosters;
  final int cardTokens;
}

const List<SpecialDeal> specialDeals = [
  SpecialDeal(
    title: 'Wool Bundle',
    blurb: 'Coins, hearts and a booster of each kind',
    price: r'$2.99',
    coins: 600,
    hearts: 3,
    boosters: {'addColumn': 1, 'clearColumn': 1, 'scissors': 1},
    cardTokens: 1,
  ),
  SpecialDeal(
    title: 'Booster Crate',
    blurb: 'Every booster, twice',
    price: r'$1.99',
    coins: 200,
    hearts: 0,
    boosters: {'addColumn': 2, 'clearColumn': 2, 'scissors': 2},
    cardTokens: 0,
  ),
  SpecialDeal(
    title: 'Card Collector',
    blurb: 'Card tokens and coins for the collection',
    price: r'$2.49',
    coins: 350,
    hearts: 2,
    boosters: {},
    cardTokens: 3,
  ),
];

/// Starter pack, one per player.
const SpecialDeal starterPack = SpecialDeal(
  title: 'Starter Pack',
  blurb: 'One time only: coins, hearts, boosters and card tokens',
  price: r'$1.99',
  coins: 800,
  hearts: 5,
  boosters: {'addColumn': 2, 'clearColumn': 2, 'scissors': 2},
  cardTokens: 2,
);

const int raceEventDurationMs = 3 * 24 * 60 * 60 * 1000;
const int dealRotationMs = 3 * 24 * 60 * 60 * 1000;

const List<String> raceRivalNames = [
  'YarnYeti',
  'WoollyFox',
  'Mittens',
  'StitchKid',
  'SkeinQueen',
  'PurlPilot',
  'BobbleBean',
];

/// Start of the current 3 day event slot.
int raceEventStart(int now) =>
    (now ~/ raceEventDurationMs) * raceEventDurationMs;

/// Rival scores at [now] for the event starting at [eventStart].
List<int> raceRivalPoints(int eventStart, int now) {
  final elapsed = (now - eventStart).clamp(0, raceEventDurationMs);
  final fraction = elapsed / raceEventDurationMs;
  final points = <int>[];
  for (var i = 0; i < raceRivalNames.length; i++) {
    final eventIndex = eventStart ~/ raceEventDurationMs;
    final h = ((eventStart ~/ 1000) + i * 977 + eventIndex * 131) % 1000;
    final max = 90 + h % 260;
    points.add((max * fraction).round());
  }
  return points;
}

const List<int> raceRankCoins = [300, 200, 150, 100, 80, 60, 50, 40];
