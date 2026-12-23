import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// How the mascot feels, which changes its eyes and mouth.
enum MascotMood { happy, celebrate, worried }

/// Pigmara's mascot: a color-shifting chameleon lounging on a yarn ball.
/// Pure vector drawing, animated through a slow hue cycle.
class ChameleonMascot extends StatefulWidget {
  const ChameleonMascot({
    super.key,
    this.size = 200,
    this.mood = MascotMood.happy,
  });

  final double size;
  final MascotMood mood;

  @override
  State<ChameleonMascot> createState() => _ChameleonMascotState();
}

class _ChameleonMascotState extends State<ChameleonMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ChameleonPainter(_controller.value, widget.mood),
        ),
      ),
    );
  }
}

class _ChameleonPainter extends CustomPainter {
  _ChameleonPainter(this.t, this.mood);

  /// 0..1 hue cycle position.
  final double t;
  final MascotMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    canvas.save();
    canvas.scale(s);

    final body = HSVColor.fromAHSV(
      1,
      (150 + t * 360) % 360,
      0.55,
      0.88,
    ).toColor();
    final bodyDark = HSLColor.fromColor(body)
        .withLightness(
          (HSLColor.fromColor(body).lightness - 0.15).clamp(0.0, 1.0),
        )
        .toColor();
    final belly = Color.lerp(body, Colors.white, 0.55)!;
    final spot = HSLColor.fromColor(body)
        .withHue((HSLColor.fromColor(body).hue + 40) % 360)
        .withLightness(0.42)
        .toColor();

    final fill = Paint()..style = PaintingStyle.fill;

    // Shadow under the whole mascot.
    fill.color = const Color(0x1843291F);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 186), width: 150, height: 18),
      fill,
    );

    // Branch.
    fill.color = const Color(0xFFB07A4F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 166, 164, 12),
        const Radius.circular(6),
      ),
      fill,
    );
    fill.color = const Color(0xFF8E5F3A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(30, 174, 140, 5),
        const Radius.circular(3),
      ),
      fill,
    );

    // Yarn ball the chameleon sits on.
    fill.color = PigTheme.honey;
    canvas.drawCircle(const Offset(74, 152), 32, fill);
    final yarn = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = PigTheme.honeyDark.withValues(alpha: 0.65);
    for (var i = -1; i <= 1; i++) {
      final path = Path()
        ..moveTo(74 - 30, 152 + i * 14)
        ..quadraticBezierTo(74, 132 + i * 16, 74 + 30, 152 + i * 14);
      canvas.drawPath(path, yarn);
    }
    canvas.drawCircle(
      const Offset(74, 152),
      32,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = PigTheme.honeyDark,
    );

    // Tail: three shrinking curls.
    fill.color = body;
    canvas.drawCircle(const Offset(44, 128), 17, fill);
    canvas.drawCircle(const Offset(33, 108), 11, fill);
    canvas.drawCircle(const Offset(45, 94), 6.5, fill);
    final tailLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = bodyDark;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(44, 128), radius: 11),
      -1.2,
      4.6,
      false,
      tailLine,
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(33, 108), radius: 6),
      -0.4,
      4.2,
      false,
      tailLine,
    );

    // Legs.
    fill.color = bodyDark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 140, 13, 24),
        const Radius.circular(6),
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(108, 140, 13, 24),
        const Radius.circular(6),
      ),
      fill,
    );

    // Body.
    canvas.save();
    canvas.translate(100, 118);
    canvas.rotate(-0.12);
    fill.color = body;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 100, height: 62),
      fill,
    );
    fill.color = belly;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(2, 12), width: 70, height: 34),
      fill,
    );
    // Belly stripes.
    final stripe = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = Color.lerp(belly, bodyDark, 0.35)!;
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(-6.0 + i * 14, 10),
          width: 22,
          height: 16,
        ),
        0.2,
        2.4,
        false,
        stripe,
      );
    }
    canvas.restore();

    // Dorsal crest bumps.
    fill.color = bodyDark;
    for (var i = 0; i < 5; i++) {
      final x = 72.0 + i * 15;
      final y = 87.0 + math.sin(i * 1.2) * 3;
      canvas.drawCircle(Offset(x, y), 5.5 - i * 0.4, fill);
    }

    // Head.
    fill.color = body;
    canvas.drawCircle(const Offset(148, 96), 28, fill);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(172, 104), width: 26, height: 17),
      fill,
    );

    // Eye turret and eye.
    fill.color = bodyDark;
    canvas.drawCircle(const Offset(150, 86), 13, fill);
    final eyeInk = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF43291F);
    switch (mood) {
      case MascotMood.celebrate:
        // A happy squint.
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(150, 88), width: 18, height: 14),
          0,
          math.pi,
          false,
          eyeInk,
        );
      case MascotMood.worried:
        fill.color = Colors.white;
        canvas.drawCircle(const Offset(150, 86), 10.5, fill);
        fill.color = const Color(0xFF43291F);
        canvas.drawCircle(const Offset(148, 82), 5.2, fill);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(150, 71), width: 16, height: 8),
          math.pi * 1.15,
          math.pi * 0.7,
          false,
          eyeInk,
        );
      case MascotMood.happy:
        fill.color = Colors.white;
        canvas.drawCircle(const Offset(150, 86), 10.5, fill);
        fill.color = const Color(0xFF43291F);
        canvas.drawCircle(const Offset(152, 86), 5.6, fill);
        fill.color = Colors.white;
        canvas.drawCircle(const Offset(153.6, 84), 1.8, fill);
    }

    // Smile.
    final mouth = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = PigTheme.cocoa;
    switch (mood) {
      case MascotMood.happy:
        canvas.drawArc(
          Rect.fromCenter(
            center: const Offset(168, 106),
            width: 20,
            height: 12,
          ),
          0.25,
          1.5,
          false,
          mouth,
        );
      case MascotMood.celebrate:
        canvas.drawArc(
          Rect.fromCenter(
            center: const Offset(168, 104),
            width: 24,
            height: 20,
          ),
          0.15,
          math.pi - 0.3,
          true,
          mouth,
        );
      case MascotMood.worried:
        canvas.drawArc(
          Rect.fromCenter(
            center: const Offset(168, 112),
            width: 18,
            height: 10,
          ),
          math.pi + 0.4,
          1.4,
          false,
          mouth,
        );
    }

    // Nostril.
    fill.color = PigTheme.cocoa.withValues(alpha: 0.7);
    canvas.drawCircle(const Offset(181, 100), 1.6, fill);

    // Spots.
    fill.color = spot;
    canvas.drawCircle(const Offset(84, 104), 6, fill);
    canvas.drawCircle(const Offset(104, 94), 4.5, fill);
    canvas.drawCircle(const Offset(64, 116), 4, fill);

    // Blush.
    fill.color = PigTheme.blush.withValues(alpha: 0.8);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(138, 111), width: 14, height: 8),
      fill,
    );

    // A little yarn strand held in the mouth.
    final strand = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = PigTheme.coral;
    final path = Path()
      ..moveTo(180, 108)
      ..cubicTo(188, 120, 182, 132, 192, 142);
    canvas.drawPath(path, strand);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChameleonPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.mood != mood;
}
