import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/cards.dart';
import '../game/game_popups.dart';
import '../game/stockroom.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/pills.dart';
import '../widgets/localized_text.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  Future<void> _openPack(BuildContext context, {bool premium = false}) async {
    final app = AppScope.of(context);
    final before = app.save.ownedCards.toSet();
    final beforeStars = Map<String, int>.of(app.save.cardStars);
    if (!app.openCardPack(catalog: allCardIds, premium: premium)) return;
    final after = app.save.ownedCards.toSet();
    final gained = after.difference(before);
    final card = gained.isEmpty ? null : cardById(gained.first);
    final starred = app.save.cardStars.entries
        .where((e) => (beforeStars[e.key] ?? 0) < e.value)
        .toList();
    final starCard = starred.isEmpty ? null : cardById(starred.first.key);
    final starCount = starred.isEmpty
        ? 0
        : app.save.cardStars[starred.first.key] ?? 0;
    await showGameDialog<void>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LText(
                  card != null
                      ? (premium ? 'Premium card!' : 'New card!')
                      : starred.isNotEmpty
                      ? 'Card star!'
                      : 'Duplicate card',
                  style: titleStyle(size: 20),
                ),
                const SizedBox(height: 12),
                CardTile(
                  card:
                      card ??
                      starCard ??
                      const GameCard(
                        id: 'dup',
                        name: 'Coin bonus',
                        colorId: 2,
                        rarity: 1,
                      ),
                  owned: true,
                  big: true,
                  stars: starCount,
                ),
                const SizedBox(height: 10),
                LText(
                  card == null
                      ? (starred.isNotEmpty
                            ? 'Star $starCount/3, +20 coins'
                            : 'You already own every card. Star + 20 coins.')
                      : card.name,
                  style: bodyStyle(),
                ),
                const SizedBox(height: 12),
                ChunkyButton(
                  label: 'NICE',
                  color: PigTheme.mint,
                  width: 200,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final save = app.save;
    final owned = save.ownedCards.toSet();
    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: PigTheme.cocoa,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LText(
                      'Cards',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(
                        color: PigTheme.cocoa.withValues(alpha: 0.08),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.style_rounded,
                          color: PigTheme.lilac,
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        LText('${save.cardToken}', style: titleStyle(size: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [PigTheme.lilac, PigTheme.pink],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LText(
                                'Card packs',
                                style: titleStyle(
                                  size: 19,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            LText(
                              '${owned.length}/${allCardIds.length}',
                              style: titleStyle(size: 14, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ChunkyButton(
                                label: 'OPEN PACK',
                                color: PigTheme.mint,
                                height: 46,
                                fontSize: 14,
                                enabled: save.cardToken > 0,
                                onTap: () => _openPack(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChunkyButton(
                                label: 'PREMIUM',
                                color: PigTheme.lilac,
                                height: 46,
                                fontSize: 12,
                                enabled: owned.length < allCardIds.length,
                                onTap: () => _openPack(context, premium: true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChunkyButton(
                                label: 'BUY 200',
                                color: PigTheme.honey,
                                height: 46,
                                fontSize: 13,
                                icon: const Icon(
                                  Icons.monetization_on_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                onTap: () => app.buyCardPack(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final set in cardSets) ...[
                    SectionTitle(
                      title: set.name,
                      action:
                          '${set.cards.where((c) => owned.contains(c.id)).length}/${set.cards.length}',
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 0.8,
                      children: [
                        for (final card in set.cards)
                          CardTile(
                            card: card,
                            owned: owned.contains(card.id),
                            stars: save.cardStars[card.id] ?? 0,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.card,
    required this.owned,
    this.big = false,
    this.stars = 0,
  });

  final GameCard card;
  final bool owned;
  final bool big;
  final int stars;

  @override
  Widget build(BuildContext context) {
    final color = woolColorOf(card.colorId);
    return Container(
      decoration: BoxDecoration(
        gradient: owned
            ? LinearGradient(
                colors: [Color.lerp(color, Colors.white, 0.35)!, color],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  PigTheme.cocoa.withValues(alpha: 0.10),
                  PigTheme.cocoa.withValues(alpha: 0.02),
                ],
              ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: owned
              ? Colors.white.withValues(alpha: 0.6)
              : PigTheme.cocoa.withValues(alpha: 0.08),
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (owned)
            YarnBall(color: color, size: big ? 64 : 30)
          else
            Icon(
              Icons.question_mark_rounded,
              color: PigTheme.cocoa.withValues(alpha: 0.35),
              size: big ? 48 : 26,
            ),
          const SizedBox(height: 4),
          LText(
            owned ? card.name : '???',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle(
              size: big ? 16 : 9.5,
              color: owned ? Colors.white : PigTheme.cocoaSoft,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < card.rarity; i++)
                Icon(
                  Icons.star_rounded,
                  size: big ? 16 : 8,
                  color: owned
                      ? Colors.white
                      : PigTheme.cocoa.withValues(alpha: 0.2),
                ),
            ],
          ),
          if (stars > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < stars; i++)
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: big ? 14 : 7,
                    color: PigTheme.honey,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

Color woolColorOf(int colorId) {
  const colors = [
    Color(0xFFF24B5C),
    Color(0xFFFF8A3D),
    Color(0xFFFFB648),
    Color(0xFFFFD84D),
    Color(0xFFB5E05A),
    Color(0xFF5FC26A),
    Color(0xFF6FD8B0),
    Color(0xFF38C4B8),
    Color(0xFF4ECBF2),
    Color(0xFF5FA8F5),
    Color(0xFF4D6DF0),
    Color(0xFF6A5BE8),
    Color(0xFF9B6BF2),
    Color(0xFFC46FF0),
    Color(0xFFF27BBE),
    Color(0xFFF26A8D),
    Color(0xFFB07A4F),
    Color(0xFFF6E7C8),
    Color(0xFFFFF9F2),
    Color(0xFFA9B0BC),
  ];
  return colors[colorId % colors.length];
}
