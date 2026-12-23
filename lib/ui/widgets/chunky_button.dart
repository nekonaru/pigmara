import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/native_bridge.dart';
import '../theme.dart';
import 'localized_text.dart';

/// A chunky rounded button with a solid bottom edge, the house style.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.darkColor,
    this.textColor = Colors.white,
    this.icon,
    this.width,
    this.height = 58,
    this.fontSize = 20,
    this.enabled = true,
  });

  final String label;
  final Color color;
  final Color? darkColor;
  final Color textColor;
  final Widget? icon;
  final double? width;
  final double height;
  final double fontSize;
  final VoidCallback onTap;
  final bool enabled;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  void _handleTap() {
    final app = AppScope.maybeOf(context);
    if (app == null || app.save.soundOn) {
      NativeBridge.playSound('tap');
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.darkColor ?? _darken(widget.color);
    final pressed = _down;
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _down = false);
              _handleTap();
            }
          : null,
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.45,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: dark,
            borderRadius: BorderRadius.circular(widget.height * 0.42),
            boxShadow: [
              BoxShadow(
                color: PigTheme.shadow,
                blurRadius: 8,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: AnimatedSlide(
            offset: pressed ? const Offset(0, 0.07) : Offset.zero,
            duration: PigMotion.quick,
            curve: PigMotion.enter,
            child: Container(
              height: widget.height - 5,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(widget.height * 0.42),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(widget.color, Colors.white, 0.25)!,
                    widget.color,
                  ],
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    widget.icon!,
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: LText(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle(
                        size: widget.fontSize,
                        color: widget.textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Color _darken(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - 0.16).clamp(0.0, 1.0)).toColor();
  }
}

/// Rounded white card with a soft shadow.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.color = PigTheme.paper,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: PigTheme.shadow,
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}
