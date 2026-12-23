import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../game/game_popups.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/localized_text.dart';

Future<void> showDailyReward(BuildContext context, AppState app) {
  return showGameDialog<void>(context, DailyRewardDialog(app: app));
}

class DailyRewardDialog extends StatelessWidget {
  const DailyRewardDialog({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final today = app.save.dailyDayIndex;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: SoftCard(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 380,
              maxHeight: MediaQuery.of(context).size.height - 90,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LText('Daily Reward', style: titleStyle(size: 26)),
                  const SizedBox(height: 4),
                  LText(
                    'Come back every day for more',
                    style: bodyStyle(size: 13),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.82,
                    children: [
                      for (var i = 0; i < AppState.dailyRewards.length; i++)
                        _DailyCell(
                          day: i + 1,
                          reward: AppState.dailyRewards[i],
                          claimed: i < today,
                          today: i == today,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ChunkyButton(
                    label: app.dailyAvailable ? 'CLAIM' : 'CLAIMED TODAY',
                    color: PigTheme.mint,
                    width: 250,
                    enabled: app.dailyAvailable,
                    onTap: () {
                      app.claimDaily();
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: LText('Later', style: bodyStyle()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyCell extends StatelessWidget {
  const _DailyCell({
    required this.day,
    required this.reward,
    required this.claimed,
    required this.today,
  });

  final int day;
  final Map<String, Object> reward;
  final bool claimed;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final active = today && !claimed;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? PigTheme.honey.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: claimed ? 0.35 : 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? PigTheme.honey
              : PigTheme.cocoa.withValues(alpha: 0.08),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LText('Day $day', style: titleStyle(size: 9.5)),
          const SizedBox(height: 3),
          Icon(
            reward['coins'] != null
                ? Icons.monetization_on_rounded
                : reward['booster'] != null
                ? Icons.auto_awesome_rounded
                : Icons.style_rounded,
            color: claimed
                ? PigTheme.cocoa.withValues(alpha: 0.3)
                : reward['coins'] != null
                ? PigTheme.honey
                : reward['booster'] != null
                ? PigTheme.coral
                : PigTheme.lilac,
            size: 22,
          ),
          const SizedBox(height: 3),
          LText(
            reward['coins'] != null
                ? '${reward['coins']}'
                : reward['booster'] != null
                ? 'x${reward['amount']}'
                : 'x${reward['cardToken']}',
            style: bodyStyle(size: 10, color: PigTheme.cocoa),
          ),
          if (claimed)
            const Icon(
              Icons.check_circle_rounded,
              color: PigTheme.mint,
              size: 14,
            ),
        ],
      ),
    );
  }
}

Future<void> showPiggyBank(BuildContext context, AppState app) {
  return showGameDialog<void>(
    context,
    PiggyBankDialog(app: app, onClose: () => Navigator.of(context).pop()),
  );
}

class PiggyBankDialog extends StatelessWidget {
  const PiggyBankDialog({super.key, required this.app, required this.onClose});

  final AppState app;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final coins = app.save.piggyBankCoins;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34),
        child: SoftCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.savings_rounded,
                size: 70,
                color: PigTheme.coral,
              ),
              const SizedBox(height: 6),
              LText('Piggy Bank', style: titleStyle(size: 24)),
              const SizedBox(height: 4),
              LText(
                coins > 0
                    ? 'You have collected $coins coins in here.'
                    : 'Win levels to fill the piggy bank.',
                style: bodyStyle(size: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ChunkyButton(
                label: coins > 0 ? 'BREAK  +$coins' : 'COME BACK LATER',
                color: PigTheme.coral,
                width: 250,
                enabled: coins > 0,
                onTap: () {
                  app.breakPiggyBank();
                  onClose();
                },
              ),
              TextButton(
                onPressed: onClose,
                child: LText('Close', style: bodyStyle()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
