import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/app_state.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import 'purchase_helper.dart';
import '../widgets/localized_text.dart';

class _BpReward {
  const _BpReward({
    required this.label,
    this.coins = 0,
    this.booster,
    this.cardTokens = 0,
  });

  final String label;
  final int coins;
  final String? booster;
  final int cardTokens;
}

const List<_BpReward> _freeRewards = [
  _BpReward(label: '50 coins', coins: 50),
  _BpReward(label: 'Scissors x1', booster: 'scissors'),
  _BpReward(label: '80 coins', coins: 80),
  _BpReward(label: 'Card token', cardTokens: 1),
  _BpReward(label: '120 coins', coins: 120),
  _BpReward(label: 'Add Column x1', booster: 'addColumn'),
  _BpReward(label: '150 coins', coins: 150),
  _BpReward(label: 'Card token', cardTokens: 1),
  _BpReward(label: '200 coins', coins: 200),
  _BpReward(label: 'Clear Column x1', booster: 'clearColumn'),
];

const List<_BpReward> _premiumRewards = [
  _BpReward(label: '150 coins', coins: 150),
  _BpReward(label: 'Card token', cardTokens: 1),
  _BpReward(label: '200 coins', coins: 200),
  _BpReward(label: 'Scissors x2', booster: 'scissors'),
  _BpReward(label: '300 coins', coins: 300),
  _BpReward(label: 'Card token', cardTokens: 1),
  _BpReward(label: '400 coins', coins: 400),
  _BpReward(label: 'Add Column x2', booster: 'addColumn'),
  _BpReward(label: '500 coins', coins: 500),
  _BpReward(label: 'Card token x2', cardTokens: 2),
];

class BattlePassScreen extends StatelessWidget {
  const BattlePassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final save = app.save;
    final tier = app.battlePassTier;
    final xpInTier = save.battlePassXp % 50;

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
                      'Battle Pass',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (save.battlePassPremium)
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: PigTheme.honey,
                      size: 28,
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
                        colors: [PigTheme.lilac, PigTheme.sky],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            LText(
                              'Tier $tier',
                              style: titleStyle(size: 22, color: Colors.white),
                            ),
                            const Spacer(),
                            LText(
                              '$xpInTier / 50 XP',
                              style: bodyStyle(size: 13, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: xpInTier / 50,
                            minHeight: 10,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.3,
                            ),
                            valueColor: const AlwaysStoppedAnimation(
                              Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        LText(
                          'Earn 12 XP for every level you clear.',
                          style: bodyStyle(size: 12, color: Colors.white),
                        ),
                        if (!save.battlePassPremium) ...[
                          const SizedBox(height: 10),
                          ChunkyButton(
                            label: 'UNLOCK PREMIUM',
                            color: PigTheme.honey,
                            height: 46,
                            fontSize: 14,
                            onTap: () async {
                              final ok = await confirmDemoPurchase(
                                context,
                                title: 'Battle Pass Premium',
                                price: r'$9.99',
                              );
                              if (ok) app.buyBattlePassPremium();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _MiniPass(app: app),
                  const SizedBox(height: 14),
                  for (var i = 0; i < _freeRewards.length; i++) ...[
                    _TierRow(
                      tier: i + 1,
                      reached: tier > i,
                      free: _freeRewards[i],
                      premium: _premiumRewards[i],
                      freeClaimed: save.battlePassClaimed.contains(i * 2),
                      premiumClaimed: save.battlePassClaimed.contains(
                        i * 2 + 1,
                      ),
                      premiumUnlocked: save.battlePassPremium,
                      onClaimFree: () => app.claimBattlePassReward(
                        i + 1,
                        false,
                        coins: _freeRewards[i].coins,
                        booster: _freeRewards[i].booster,
                        cardTokens: _freeRewards[i].cardTokens,
                      ),
                      onClaimPremium: () => app.claimBattlePassReward(
                        i + 1,
                        true,
                        coins: _premiumRewards[i].coins,
                        booster: _premiumRewards[i].booster,
                        cardTokens: _premiumRewards[i].cardTokens,
                      ),
                    ),
                    const SizedBox(height: 8),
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

const List<_BpReward> _miniRewards = [
  _BpReward(label: '60 coins', coins: 60),
  _BpReward(label: 'Scissors', booster: 'scissors'),
  _BpReward(label: 'Card token', cardTokens: 1),
  _BpReward(label: '150 coins', coins: 150),
  _BpReward(label: '300 coins', coins: 300),
];

/// Short event track inside the battle pass screen.
class _MiniPass extends StatelessWidget {
  const _MiniPass({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final save = app.save;
    final tier = app.miniBpTier;
    final xpInTier = save.miniBpXp % 20;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: PigTheme.mint.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: PigTheme.mint, size: 20),
              const SizedBox(width: 4),
              LText('Mini Pass', style: titleStyle(size: 15)),
              const Spacer(),
              LText('$tier / 5', style: bodyStyle(size: 12)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: xpInTier / 20,
              minHeight: 8,
              backgroundColor: PigTheme.cocoa.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation(PigTheme.mint),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _miniRewards.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => app.claimMiniBpReward(
                      i,
                      coins: _miniRewards[i].coins,
                      booster: _miniRewards[i].booster,
                      cardTokens: _miniRewards[i].cardTokens,
                    ),
                    child: Container(
                      margin: EdgeInsets.only(
                        right: i == _miniRewards.length - 1 ? 0 : 5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: save.miniBpClaimed.contains(i)
                            ? PigTheme.mint.withValues(alpha: 0.3)
                            : i < tier
                            ? PigTheme.honey.withValues(alpha: 0.25)
                            : PigTheme.cocoa.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            save.miniBpClaimed.contains(i)
                                ? Icons.check_circle_rounded
                                : i < tier
                                ? Icons.card_giftcard_rounded
                                : Icons.lock_rounded,
                            size: 15,
                            color: i < tier
                                ? PigTheme.cocoa
                                : PigTheme.cocoa.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 2),
                          LText(
                            _miniRewards[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: bodyStyle(
                              size: 8,
                              color: i < tier
                                  ? PigTheme.cocoa
                                  : PigTheme.cocoa.withValues(alpha: 0.35),
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({
    required this.tier,
    required this.reached,
    required this.free,
    required this.premium,
    required this.freeClaimed,
    required this.premiumClaimed,
    required this.premiumUnlocked,
    required this.onClaimFree,
    required this.onClaimPremium,
  });

  final int tier;
  final bool reached;
  final _BpReward free;
  final _BpReward premium;
  final bool freeClaimed;
  final bool premiumClaimed;
  final bool premiumUnlocked;
  final VoidCallback onClaimFree;
  final VoidCallback onClaimPremium;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: reached
              ? PigTheme.lilac.withValues(alpha: 0.5)
              : PigTheme.cocoa.withValues(alpha: 0.06),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: reached
                  ? PigTheme.lilac
                  : PigTheme.cocoa.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: LText(
                '$tier',
                style: titleStyle(size: 14, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _RewardChip(
            reward: free,
            claimed: freeClaimed,
            enabled: reached && !freeClaimed,
            color: PigTheme.mint,
            onTap: onClaimFree,
          ),
          const SizedBox(width: 6),
          _RewardChip(
            reward: premium,
            claimed: premiumClaimed,
            enabled: reached && premiumUnlocked && !premiumClaimed,
            color: PigTheme.honey,
            premium: true,
            onTap: onClaimPremium,
          ),
        ],
      ),
    );
  }
}

class _RewardChip extends StatelessWidget {
  const _RewardChip({
    required this.reward,
    required this.claimed,
    required this.enabled,
    required this.color,
    required this.onTap,
    this.premium = false,
  });

  final _BpReward reward;
  final bool claimed;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: claimed
                ? color.withValues(alpha: 0.25)
                : enabled
                ? color.withValues(alpha: 0.18)
                : PigTheme.cocoa.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: premium
                  ? PigTheme.honey.withValues(alpha: 0.6)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Icon(
                claimed
                    ? Icons.check_circle_rounded
                    : premium
                    ? Icons.workspace_premium_rounded
                    : Icons.card_giftcard_rounded,
                size: 15,
                color: claimed
                    ? color
                    : enabled
                    ? PigTheme.cocoa
                    : PigTheme.cocoa.withValues(alpha: 0.3),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: LText(
                  reward.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(
                    size: 10,
                    color: enabled || claimed
                        ? PigTheme.cocoa
                        : PigTheme.cocoa.withValues(alpha: 0.35),
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
