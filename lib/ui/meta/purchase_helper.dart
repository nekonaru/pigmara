import 'package:flutter/material.dart';

import '../game/game_popups.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/localized_text.dart';

/// Pigmara ships without billing SDKs. Purchases are clearly marked demos.
Future<bool> confirmDemoPurchase(
  BuildContext context, {
  required String title,
  required String price,
  String blurb = 'This is a demo purchase. No real money is charged.',
}) async {
  final result = await showGameDialog<bool>(
    context,
    Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: SoftCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shopping_bag_rounded,
                color: PigTheme.honey,
                size: 42,
              ),
              const SizedBox(height: 8),
              LText(
                title,
                style: titleStyle(size: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              LText(price, style: titleStyle(size: 18, color: PigTheme.coral)),
              const SizedBox(height: 6),
              LText(
                blurb,
                style: bodyStyle(size: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ChunkyButton(
                label: 'CONFIRM',
                color: PigTheme.mint,
                width: 220,
                onTap: () => Navigator.of(context).pop(true),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: LText('Cancel', style: bodyStyle()),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result == true;
}
