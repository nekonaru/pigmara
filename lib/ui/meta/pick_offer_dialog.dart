import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../../data/live_ops.dart';
import '../game/game_popups.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/localized_text.dart';

Future<void> showPickOffer(BuildContext context, AppState app) {
  return showGameDialog<void>(context, PickOfferDialog(app: app));
}

/// The three-choice reward offered every ten cleared levels.
class PickOfferDialog extends StatelessWidget {
  const PickOfferDialog({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: SoftCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LText('CHOOSE YOUR OFFER', style: titleStyle(size: 18)),
              const SizedBox(height: 4),
              LText(
                'Ten levels cleared. Pick one reward.',
                style: bodyStyle(size: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < pickOptions.length; i++) ...[
                _PickRow(
                  option: pickOptions[i],
                  onTap: () {
                    app.claimPick(i);
                    Navigator.of(context).pop();
                  },
                ),
                if (i < pickOptions.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({required this.option, required this.onTap});

  final PickOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              PigTheme.honey.withValues(alpha: 0.88),
              PigTheme.coral.withValues(alpha: 0.88),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(option.icon, color: Colors.white, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: LText(
                option.title,
                style: titleStyle(size: 15, color: Colors.white),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
