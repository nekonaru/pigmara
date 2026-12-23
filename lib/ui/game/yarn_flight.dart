import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A single yarn strand flying from the sculpture into a stockroom cell.
class YarnFlight {
  YarnFlight({
    required this.start,
    required this.end,
    required this.color,
    required this.startedAt,
  });

  final Offset start;
  final Offset end;
  final Color color;
  final double startedAt;

  static const double duration = 0.5;

  double get age => startedAt;
}

/// A burst of sparks at a stockroom cell when a column pops.
class PopBurst {
  PopBurst({required this.at, required this.color, required this.startedAt});

  final Offset at;
  final Color color;
  final double startedAt;

  static const double duration = 0.45;
}

/// Draws in-flight yarn strands and the rope trail they leave behind.
class YarnFlightLayer extends StatelessWidget {
  const YarnFlightLayer({
    super.key,
    required this.flights,
    required this.bursts,
    required this.clock,
    required this.repaint,
  });

  final List<YarnFlight> flights;
  final List<PopBurst> bursts;
  final double Function() clock;
  final Listenable repaint;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _FlightPainter(flights, bursts, clock, repaint),
        size: Size.infinite,
      ),
    );
  }
}

class _FlightPainter extends CustomPainter {
  _FlightPainter(this.flights, this.bursts, this.clock, Listenable repaint)
    : super(repaint: repaint);

  final List<YarnFlight> flights;
  final List<PopBurst> bursts;
  final double Function() clock;

  @override
  void paint(Canvas canvas, Size size) {
    final now = clock();
    for (final burst in bursts) {
      final age = now - burst.startedAt;
      if (age < 0 || age > PopBurst.duration) continue;
      final t = age / PopBurst.duration;
      final eased = Curves.easeOut.transform(t);
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - t) + 0.5
        ..color = burst.color.withValues(alpha: (1 - t) * 0.8);
      canvas.drawCircle(burst.at, 10 + 34 * eased, ring);
      for (var i = 0; i < 8; i++) {
        final angle = i * math.pi / 4 + 0.3;
        final dist = 8 + 30 * eased;
        canvas.drawCircle(
          burst.at + Offset(math.cos(angle), math.sin(angle)) * dist,
          (1 - t) * 4,
          Paint()..color = burst.color.withValues(alpha: 1 - t),
        );
      }
    }

    for (final flight in flights) {
      final age = now - flight.startedAt;
      if (age < 0 || age > YarnFlight.duration) continue;
      final t = Curves.easeOutCubic.transform(age / YarnFlight.duration);
      final control = Offset(
        (flight.start.dx + flight.end.dx) / 2,
        math.min(flight.start.dy, flight.end.dy) - 70,
      );
      final pos = _bezier(flight.start, control, flight.end, t);

      final rope = Path()
        ..moveTo(flight.start.dx, flight.start.dy)
        ..quadraticBezierTo(control.dx, control.dy, pos.dx, pos.dy);
      canvas.drawPath(
        rope,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = flight.color.withValues(alpha: 0.5 * (1 - t) + 0.2),
      );

      // Yarn ball.
      final radius = 11.0 - 2 * t;
      canvas.drawCircle(pos, radius, Paint()..color = flight.color);
      canvas.drawCircle(
        pos + const Offset(-3, -3),
        radius * 0.35,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );

      if (t > 0.85) {
        final sparkle = (t - 0.85) / 0.15;
        canvas.drawCircle(
          pos,
          radius * (1 + sparkle * 1.4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = flight.color.withValues(alpha: (1 - sparkle) * 0.7),
        );
      }
    }
  }

  static Offset _bezier(Offset a, Offset b, Offset c, double t) {
    final u = 1 - t;
    return a * (u * u) + b * (2 * u * t) + c * (t * t);
  }

  @override
  bool shouldRepaint(covariant _FlightPainter oldDelegate) => true;
}
