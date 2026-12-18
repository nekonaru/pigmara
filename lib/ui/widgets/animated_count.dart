import 'package:flutter/material.dart';

import '../theme.dart';

/// A number that rolls smoothly whenever it changes.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount(
    this.value, {
    super.key,
    this.style,
    this.prefix = '',
    this.duration = PigMotion.slow,
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: PigMotion.enter,
      builder: (context, animated, _) =>
          Text('$prefix${animated.round()}', style: style),
    );
  }
}
