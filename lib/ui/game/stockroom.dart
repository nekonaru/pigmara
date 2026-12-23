import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game/game_controller.dart';
import '../../game/palette.dart';
import '../theme.dart';
import '../widgets/localized_text.dart';

/// A round ball of yarn drawn with a few curved strands.
class YarnBall extends StatelessWidget {
  const YarnBall({super.key, required this.color, this.size = 26, this.label});

  final Color color;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _YarnBallPainter(color, label),
    );
  }
}

class _YarnBallPainter extends CustomPainter {
  _YarnBallPainter(this.color, this.label);

  final Color color;
  final String? label;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final fill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        colors: [
          Color.lerp(color, Colors.white, 0.45)!,
          color,
          Color.lerp(color, Colors.black, 0.18)!,
        ],
        stops: const [0, 0.55, 1],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, fill);

    final strand = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, r * 0.16)
      ..strokeCap = StrokeCap.round
      ..color = Color.lerp(color, Colors.black, 0.22)!.withValues(alpha: 0.5);
    for (var i = -1; i <= 1; i++) {
      final path = Path()
        ..moveTo(r * 0.12, r + i * r * 0.45)
        ..quadraticBezierTo(
          r,
          r + i * r * 0.75 - r * 0.30,
          size.width - r * 0.12,
          r + i * r * 0.45,
        );
      canvas.drawPath(path, strand);
    }
    canvas.drawCircle(
      Offset(r * 0.7, r * 0.6),
      r * 0.18,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    final text = label;
    if (text != null) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: inkFor(color),
            fontSize: size.width * 0.44,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(r - painter.width / 2, r - painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _YarnBallPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.label != label;
}

/// One stockroom slot showing the yarn it holds.
class StockroomCellView extends StatelessWidget {
  const StockroomCellView({
    super.key,
    required this.cell,
    this.cellKey,
    this.width = 58,
    this.height = 74,
    this.highlighted = false,
    this.colorblind = false,
  });

  final QueueCell cell;
  final GlobalKey? cellKey;
  final double width;
  final double height;
  final bool highlighted;
  final bool colorblind;

  @override
  Widget build(BuildContext context) {
    final yarns = cell.yarns;
    return Container(
      key: cellKey,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: cell.locked
            ? PigTheme.cocoa.withValues(alpha: 0.12)
            : highlighted
            ? PigTheme.honey.withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cell.locked
              ? PigTheme.cocoa.withValues(alpha: 0.15)
              : highlighted
              ? PigTheme.honey
              : PigTheme.cocoa.withValues(alpha: 0.10),
          width: 2,
        ),
        boxShadow: cell.locked
            ? null
            : [
                BoxShadow(
                  color: PigTheme.cocoa.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: cell.locked
          ? Center(
              child: Icon(
                Icons.lock_rounded,
                size: width * 0.42,
                color: PigTheme.cocoa.withValues(alpha: 0.35),
              ),
            )
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: SizedBox(
                key: ValueKey<int>(yarns.length),
                width: width,
                height: height,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      top: 5,
                      left: 5,
                      child: Row(
                        children: [
                          for (var k = 0; k < cell.capacity; k++)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: k < yarns.length
                                    ? PigTheme.cocoa.withValues(alpha: 0.55)
                                    : PigTheme.cocoa.withValues(alpha: 0.12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      child: Container(
                        width: width * 0.62,
                        height: 8,
                        decoration: BoxDecoration(
                          color: PigTheme.cocoa.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    for (var i = 0; i < yarns.length; i++)
                      Positioned(
                        bottom: 10 + i * (height * 0.24),
                        child: YarnBall(
                          color:
                              woolPalette[yarns[i] % woolPalette.length].color,
                          size: width * 0.52,
                          label: colorblind ? colorLetter(yarns[i]) : null,
                        ),
                      ),
                    if (yarns.length > 1)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: PigTheme.cocoa,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: LText(
                            '${yarns.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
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
