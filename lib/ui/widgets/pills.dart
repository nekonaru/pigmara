import 'package:flutter/material.dart';

import '../theme.dart';
import 'animated_count.dart';
import 'countdown_text.dart';
import 'localized_text.dart';

class CoinPill extends StatelessWidget {
  const CoinPill({super.key, required this.coins, this.onTap, this.width});

  final int coins;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: PigTheme.cocoa.withValues(alpha: 0.08),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on_rounded,
              color: PigTheme.honey,
              size: 22,
            ),
            const SizedBox(width: 5),
            AnimatedCount(coins, style: titleStyle(size: 14)),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: PigTheme.mint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HeartsPill extends StatelessWidget {
  const HeartsPill({
    super.key,
    required this.hearts,
    this.timerTarget,
    this.onTap,
  });

  final int hearts;
  final DateTime? timerTarget;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: PigTheme.cocoa.withValues(alpha: 0.08),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_rounded, color: PigTheme.coral, size: 21),
            const SizedBox(width: 5),
            AnimatedCount(hearts, style: titleStyle(size: 14)),
            if (timerTarget != null) ...[
              const SizedBox(width: 6),
              CountdownText(
                target: timerTarget!,
                style: bodyStyle(size: 11, color: PigTheme.cocoaSoft),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class IconCircleButton extends StatelessWidget {
  const IconCircleButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
    this.size = 46,
    this.badge = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: PigTheme.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: size * 0.5),
          ),
          if (badge)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: PigTheme.coral,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A labelled circular action used on the home screen.
class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconCircleButton(
            icon: icon,
            color: color,
            onTap: onTap,
            size: 54,
            badge: badge,
          ),
          const SizedBox(height: 6),
          LText(label, style: titleStyle(size: 11.5, color: PigTheme.cocoa)),
        ],
      ),
    );
  }
}

/// Compact section header with an optional trailing action.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LText(title, style: titleStyle(size: 20)),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: LText(
              action!,
              style: bodyStyle(size: 13, color: PigTheme.coral),
            ),
          ),
      ],
    );
  }
}
