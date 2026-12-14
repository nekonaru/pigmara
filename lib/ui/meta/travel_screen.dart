import 'package:flutter/material.dart';

import '../../app.dart';
import '../theme.dart';

class TravelCity {
  const TravelCity({
    required this.name,
    required this.tagline,
    required this.icon,
    required this.colors,
    required this.postcardsNeeded,
  });

  final String name;
  final String tagline;
  final IconData icon;
  final List<Color> colors;
  final int postcardsNeeded;
}

const travelCities = [
  TravelCity(
    name: 'Tokyo',
    tagline: 'Lanterns, petals and paper cranes.',
    icon: Icons.temple_buddhist_rounded,
    colors: [Color(0xFFFF9EB5), Color(0xFFF26A8D)],
    postcardsNeeded: 1,
  ),
  TravelCity(
    name: 'Paris',
    tagline: 'Soft light over the river.',
    icon: Icons.account_balance_rounded,
    colors: [Color(0xFFB79CF7), Color(0xFF8E70D6)],
    postcardsNeeded: 2,
  ),
  TravelCity(
    name: 'London',
    tagline: 'Rainy streets and warm tea.',
    icon: Icons.umbrella_rounded,
    colors: [Color(0xFF8FC5F7), Color(0xFF5FA8F5)],
    postcardsNeeded: 3,
  ),
  TravelCity(
    name: 'New York',
    tagline: 'Neon nights and yellow cabs.',
    icon: Icons.location_city_rounded,
    colors: [Color(0xFFFF8E8E), Color(0xFFFF6F7D)],
    postcardsNeeded: 4,
  ),
  TravelCity(
    name: 'Shanghai',
    tagline: 'Riverside gardens at dusk.',
    icon: Icons.local_florist_rounded,
    colors: [Color(0xFFFFD08A), Color(0xFFFFB648)],
    postcardsNeeded: 5,
  ),
  TravelCity(
    name: 'Singapore',
    tagline: 'Green towers by the bay.',
    icon: Icons.park_rounded,
    colors: [Color(0xFF8FE3C4), Color(0xFF57C99B)],
    postcardsNeeded: 6,
  ),
  TravelCity(
    name: 'Sydney',
    tagline: 'Waves under the harbour.',
    icon: Icons.waves_rounded,
    colors: [Color(0xFF7FE0E8), Color(0xFF38C4B8)],
    postcardsNeeded: 7,
  ),
  TravelCity(
    name: 'Dubai',
    tagline: 'Golden dunes and tall towers.',
    icon: Icons.aod_rounded,
    colors: [Color(0xFFF7C873), Color(0xFFD9A03F)],
    postcardsNeeded: 8,
  ),
];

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
                  Text('Travel Album', style: titleStyle(size: 24)),
                  const Spacer(),
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(
                        color: PigTheme.cocoa.withValues(alpha: 0.08),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.photo_library_rounded,
                          color: PigTheme.mint,
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        Text('$postcards', style: titleStyle(size: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Win levels to collect postcards. Each postcard fills one page of your album.',
                    style: bodyStyle(size: 13),
                  ),
                  const SizedBox(height: 14),
                  for (final city in travelCities) ...[
                    _CityCard(
                      city: city,
                      unlocked: postcards >= city.postcardsNeeded,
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
  const _CityCard({required this.city, required this.unlocked});

  final TravelCity city;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: unlocked
            ? LinearGradient(
                colors: city.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  PigTheme.cocoa.withValues(alpha: 0.16),
                  PigTheme.cocoa.withValues(alpha: 0.05),
                ],
              ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: city.colors.last.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              unlocked ? city.icon : Icons.lock_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  unlocked ? city.name : 'Locked page',
                  style: titleStyle(size: 20, color: Colors.white),
                ),
                const SizedBox(height: 3),
                Text(
                  unlocked
                      ? city.tagline
                      : 'Win ${city.postcardsNeeded * 5} levels to unlock ${city.name}',
                  style: bodyStyle(size: 12, color: Colors.white),
                ),
              ],
            ),
          ),
          if (unlocked)
            const Icon(
              Icons.sticky_note_2_rounded,
              color: Colors.white70,
              size: 26,
            ),
        ],
      ),
    );
  }
}
