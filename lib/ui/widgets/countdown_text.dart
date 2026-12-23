import 'dart:async';

import 'package:flutter/material.dart';

import 'localized_text.dart';

/// Ticking countdown label used by event and shop timers.
class CountdownText extends StatefulWidget {
  const CountdownText({
    super.key,
    required this.target,
    this.style,
    this.prefix = '',
  });

  final DateTime target;
  final TextStyle? style;
  final String prefix;

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.target.difference(DateTime.now());
    final text = left.isNegative
        ? 'now'
        : left.inDays >= 1
        ? '${left.inDays}d ${left.inHours % 24}h'
        : left.inHours >= 1
        ? '${left.inHours}h ${left.inMinutes % 60}m'
        : '${left.inMinutes}m ${left.inSeconds % 60}s';
    return LText(
      '${widget.prefix}$text',
      style: widget.style ?? const TextStyle(fontSize: 12),
    );
  }
}
