import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../game/game_popups.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/localized_text.dart';

Future<void> showRatePrompt(BuildContext context, AppState app) {
  return showGameDialog<void>(context, RateDialog(app: app));
}

/// Asks the player to rate the game after a few wins.
class RateDialog extends StatefulWidget {
  const RateDialog({super.key, required this.app});

  final AppState app;

  @override
  State<RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<RateDialog> {
  int _stars = 0;

  void _send() {
    widget.app.markRateShown(dismissed: _stars < 4);
    Navigator.of(context).pop();
    if (_stars < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LText(
            'Thanks for the feedback!',
            style: bodyStyle(color: Colors.white),
          ),
          backgroundColor: PigTheme.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: SoftCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LText('Enjoying Pigmara?', style: titleStyle(size: 22)),
              const SizedBox(height: 4),
              LText(
                'Tap the stars to tell us how it feels.',
                style: bodyStyle(size: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    GestureDetector(
                      onTap: () => setState(() => _stars = i),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 120),
                        scale: _stars >= i ? 1.15 : 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Icon(
                            _stars >= i
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 36,
                            color: _stars >= i
                                ? PigTheme.honey
                                : PigTheme.cocoa.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (_stars >= 4) ...[
                const SizedBox(height: 8),
                LText(
                  'Glad you like it!',
                  style: bodyStyle(size: 12, color: PigTheme.mintDark),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              ChunkyButton(
                label: 'SEND',
                color: PigTheme.mint,
                width: 210,
                enabled: _stars > 0,
                onTap: _send,
              ),
              TextButton(
                onPressed: () {
                  widget.app.markRateShown(dismissed: true);
                  Navigator.of(context).pop();
                },
                child: LText('Maybe later', style: bodyStyle()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
