import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/pills.dart';
import '../widgets/localized_text.dart';

class TravelCity {
  const TravelCity({
    required this.id,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.colors,
    required this.postcardsNeeded,
    required this.landmark,
  });

  final String id;
  final String name;
  final String tagline;
  final IconData icon;
  final List<Color> colors;
  final int postcardsNeeded;
  final Landmark landmark;
}

enum Landmark {
  tokyo,
  paris,
  london,
  newYork,
  shanghai,
  singapore,
  sydney,
  dubai,
}

const travelCities = [
  TravelCity(
    id: 'tokyo',
    name: 'Tokyo',
    tagline: 'Lanterns, petals and paper cranes.',
    icon: Icons.temple_buddhist_rounded,
    colors: [Color(0xFFFF9EB5), Color(0xFFF26A8D)],
    postcardsNeeded: 1,
    landmark: Landmark.tokyo,
  ),
  TravelCity(
    id: 'paris',
    name: 'Paris',
    tagline: 'Soft light over the river.',
    icon: Icons.account_balance_rounded,
    colors: [Color(0xFFB79CF7), Color(0xFF8E70D6)],
    postcardsNeeded: 2,
    landmark: Landmark.paris,
  ),
  TravelCity(
    id: 'london',
    name: 'London',
    tagline: 'Rainy streets and warm tea.',
    icon: Icons.umbrella_rounded,
    colors: [Color(0xFF8FC5F7), Color(0xFF5FA8F5)],
    postcardsNeeded: 3,
    landmark: Landmark.london,
  ),
  TravelCity(
    id: 'newyork',
    name: 'New York',
    tagline: 'Neon nights and yellow cabs.',
    icon: Icons.location_city_rounded,
    colors: [Color(0xFFFF8E8E), Color(0xFFFF6F7D)],
    postcardsNeeded: 4,
    landmark: Landmark.newYork,
  ),
  TravelCity(
    id: 'shanghai',
    name: 'Shanghai',
    tagline: 'Riverside gardens at dusk.',
    icon: Icons.local_florist_rounded,
    colors: [Color(0xFFFFD08A), Color(0xFFFFB648)],
    postcardsNeeded: 5,
    landmark: Landmark.shanghai,
  ),
  TravelCity(
    id: 'singapore',
    name: 'Singapore',
    tagline: 'Green towers by the bay.',
    icon: Icons.park_rounded,
    colors: [Color(0xFF8FE3C4), Color(0xFF57C99B)],
    postcardsNeeded: 6,
    landmark: Landmark.singapore,
  ),
  TravelCity(
    id: 'sydney',
    name: 'Sydney',
    tagline: 'Waves under the harbour.',
    icon: Icons.waves_rounded,
    colors: [Color(0xFF7FE0E8), Color(0xFF38C4B8)],
    postcardsNeeded: 7,
    landmark: Landmark.sydney,
  ),
  TravelCity(
    id: 'dubai',
    name: 'Dubai',
    tagline: 'Golden dunes and tall towers.',
    icon: Icons.aod_rounded,
    colors: [Color(0xFFF7C873), Color(0xFFD9A03F)],
    postcardsNeeded: 8,
    landmark: Landmark.dubai,
  ),
];

const int travelPartCost = 150;

class TravelScreen extends StatelessWidget {
  const TravelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final postcards = app.save.postcards;
    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: PigTheme.cocoa,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LText(
                      'Travel Album',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  CoinPill(coins: app.save.coins),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.photo_library_rounded,
                        color: PigTheme.mint,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: LText(
                          '$postcards postcards collected',
                          style: bodyStyle(size: 12.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LText(
                          'Win levels to earn more',
                          style: bodyStyle(size: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final city in travelCities) ...[
                    _CityCard(
                      city: city,
                      unlocked: postcards >= city.postcardsNeeded,
                      parts: app.travelPartOf(city.id),
                      onBuild: () =>
                          app.buildTravelPart(city.id, travelPartCost),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityCard extends StatelessWidget {
  const _CityCard({
    required this.city,
    required this.unlocked,
    required this.parts,
    required this.onBuild,
  });

  final TravelCity city;
  final bool unlocked;
  final int parts;
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: PigTheme.cocoa.withValues(alpha: 0.06),
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 86,
                  height: 86,
                  child: CustomPaint(
                    painter: _CityScenePainter(
                      city: city,
                      parts: unlocked ? parts : 0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LText(
                      unlocked ? city.name : 'Locked page',
                      style: titleStyle(size: 17),
                    ),
                    const SizedBox(height: 2),
                    LText(
                      unlocked
                          ? city.tagline
                          : 'Win ${city.postcardsNeeded * 5} levels to unlock ${city.name}',
                      style: bodyStyle(size: 11.5),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(
                              i < parts
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              size: 16,
                              color: i < parts
                                  ? PigTheme.mint
                                  : PigTheme.cocoa.withValues(alpha: 0.2),
                            ),
                          ),
                        LText('$parts/3 built', style: bodyStyle(size: 10.5)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (unlocked)
            parts < 3
                ? ChunkyButton(
                    label: 'BUILD · $travelPartCost',
                    color: PigTheme.honey,
                    height: 42,
                    fontSize: 13,
                    width: double.infinity,
                    icon: const Icon(
                      Icons.monetization_on_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                    onTap: onBuild,
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: PigTheme.mint.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: PigTheme.mint,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        LText('Page complete!', style: titleStyle(size: 12)),
                      ],
                    ),
                  ),
        ],
      ),
    );
  }
}

/// Simple illustrated city scene that grows with the built parts.
class _CityScenePainter extends CustomPainter {
  _CityScenePainter({required this.city, required this.parts});

  final TravelCity city;
  final int parts;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromLTWH(0, 0, w, h);
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: parts > 0
            ? city.colors
            : [
                PigTheme.cocoa.withValues(alpha: 0.14),
                PigTheme.cocoa.withValues(alpha: 0.04),
              ],
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    if (parts == 0) {
      final lock = Paint()..color = Colors.white.withValues(alpha: 0.75);
      canvas.drawCircle(Offset(w / 2, h / 2), 13, lock);
      final q = Paint()
        ..color = PigTheme.cocoa.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w / 2, h / 2 - 3), radius: 5.5),
        math.pi,
        math.pi,
        false,
        q,
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(w / 2, h / 2 + 4), width: 11, height: 8),
        Paint()..color = PigTheme.cocoa.withValues(alpha: 0.5),
      );
      return;
    }

    final s = w / 100;
    canvas.save();
    canvas.scale(s);

    // Part 1: ground and water.
    canvas.drawRect(
      Rect.fromLTWH(0, 74, 100, 26),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.drawOval(
      Rect.fromLTWH(-10, 70, 120, 22),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    // Part 2: the landmark.
    if (parts >= 2) {
      _landmark(canvas, city.landmark);
    }

    // Part 3: decorations.
    if (parts >= 3) {
      final sun = Paint()..color = Colors.white.withValues(alpha: 0.65);
      canvas.drawCircle(const Offset(78, 22), 9, sun);
      final cloud = Paint()..color = Colors.white.withValues(alpha: 0.5);
      canvas.drawOval(const Rect.fromLTWH(8, 16, 24, 9), cloud);
      canvas.drawOval(const Rect.fromLTWH(16, 11, 18, 9), cloud);
      final bird = Paint()
        ..color = PigTheme.cocoa.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawArc(
        const Rect.fromLTWH(40, 14, 8, 6),
        math.pi,
        math.pi,
        false,
        bird,
      );
      canvas.drawArc(
        const Rect.fromLTWH(46, 14, 8, 6),
        math.pi,
        math.pi,
        false,
        bird,
      );
    }

    canvas.restore();
  }

  void _landmark(Canvas canvas, Landmark landmark) {
    final ink = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final dark = Paint()..color = PigTheme.cocoa.withValues(alpha: 0.45);
    switch (landmark) {
      case Landmark.tokyo:
        // Pagoda.
        for (var i = 0; i < 3; i++) {
          final y = 66.0 - i * 13;
          final w = 34.0 - i * 6;
          final path = Path()
            ..moveTo(50 - w / 2, y)
            ..lineTo(50, y - 9)
            ..lineTo(50 + w / 2, y)
            ..close();
          canvas.drawPath(path, ink);
          canvas.drawRect(Rect.fromLTWH(50 - w / 2 - 2, y - 1, w + 4, 3), ink);
        }
        canvas.drawRect(const Rect.fromLTWH(48, 40, 4, 30), dark);
      case Landmark.paris:
        // Eiffel.
        final path = Path()
          ..moveTo(50, 24)
          ..lineTo(60, 74)
          ..lineTo(40, 74)
          ..close();
        canvas.drawPath(path, ink);
        canvas.drawRect(const Rect.fromLTWH(42, 56, 16, 3), ink);
        canvas.drawRect(const Rect.fromLTWH(45, 44, 10, 3), ink);
      case Landmark.london:
        canvas.drawRect(const Rect.fromLTWH(44, 30, 12, 44), ink);
        canvas.drawRect(const Rect.fromLTWH(39, 28, 22, 6), ink);
        canvas.drawCircle(const Offset(50, 42), 5, dark);
        canvas.drawRect(const Rect.fromLTWH(30, 60, 8, 14), ink);
      case Landmark.newYork:
        for (final b in [
          (14.0, 48.0, 12.0, 26.0),
          (30.0, 36.0, 14.0, 38.0),
          (48.0, 44.0, 12.0, 30.0),
          (64.0, 30.0, 14.0, 44.0),
          (82.0, 52.0, 10.0, 22.0),
        ]) {
          canvas.drawRect(Rect.fromLTWH(b.$1, b.$2, b.$3, b.$4), ink);
        }
        canvas.drawRect(const Rect.fromLTWH(69, 18, 3, 12), dark);
      case Landmark.shanghai:
        canvas.drawRect(const Rect.fromLTWH(48, 34, 4, 40), ink);
        canvas.drawCircle(const Offset(50, 52), 9, ink);
        canvas.drawCircle(
          const Offset(50, 52),
          4,
          Paint()..color = PigTheme.cocoa.withValues(alpha: 0.3),
        );
        canvas.drawCircle(const Offset(50, 30), 5, ink);
        canvas.drawRect(const Rect.fromLTWH(50, 30, 3, 22), dark);
      case Landmark.singapore:
        canvas.drawRect(const Rect.fromLTWH(30, 56, 40, 8), ink);
        final curve = Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4;
        canvas.drawArc(
          const Rect.fromLTWH(30, 34, 40, 26),
          math.pi,
          math.pi,
          false,
          curve,
        );
        canvas.drawRect(const Rect.fromLTWH(49, 44, 2, 13), dark);
      case Landmark.sydney:
        for (var i = 0; i < 3; i++) {
          final path = Path()
            ..moveTo(30.0 + i * 15, 66)
            ..quadraticBezierTo(38.0 + i * 15, 38, 46.0 + i * 15, 66);
          canvas.drawPath(
            path,
            Paint()..color = Colors.white.withValues(alpha: 0.9),
          );
        }
        canvas.drawRect(const Rect.fromLTWH(22, 66, 60, 3), ink);
      case Landmark.dubai:
        final path = Path()
          ..moveTo(50, 14)
          ..lineTo(57, 70)
          ..lineTo(43, 70)
          ..close();
        canvas.drawPath(path, ink);
        canvas.drawRect(const Rect.fromLTWH(48, 10, 4, 6), dark);
    }
  }

  @override
  bool shouldRepaint(covariant _CityScenePainter oldDelegate) =>
      oldDelegate.parts != parts || oldDelegate.city.id != city.id;
}
