import 'package:flutter/material.dart';

import '../theme.dart';

/// Soft backdrop accents for the stage, one set per twenty levels.
class StageTheme {
  const StageTheme({required this.glow, required this.dots});

  /// The big soft circle behind the sculpture.
  final Color glow;

  /// Six dot colors, used in order.
  final List<Color> dots;
}

const List<StageTheme> _themes = [
  // Cozy kitchen: warm pastry tones.
  StageTheme(
    glow: PigTheme.blush,
    dots: [
      PigTheme.honey,
      PigTheme.mint,
      PigTheme.lilac,
      PigTheme.sky,
      PigTheme.coral,
      PigTheme.honey,
    ],
  ),
  // Garden: greens and petals.
  StageTheme(
    glow: PigTheme.mint,
    dots: [
      PigTheme.mint,
      PigTheme.pink,
      PigTheme.honey,
      PigTheme.lilac,
      PigTheme.mint,
      PigTheme.coral,
    ],
  ),
  // Beach: sky, sand and sea.
  StageTheme(
    glow: PigTheme.sky,
    dots: [
      PigTheme.sky,
      PigTheme.honey,
      PigTheme.mint,
      PigTheme.coral,
      PigTheme.sky,
      PigTheme.pink,
    ],
  ),
  // Night: lilac and moon tones.
  StageTheme(
    glow: PigTheme.lilac,
    dots: [
      PigTheme.lilac,
      PigTheme.sky,
      PigTheme.pink,
      PigTheme.honey,
      PigTheme.lilac,
      PigTheme.mint,
    ],
  ),
];

StageTheme stageThemeFor(int levelNumber) =>
    stageThemeAt(((levelNumber - 1) ~/ 20) % _themes.length);

/// Theme names shown in Settings, one per card set.
const List<String> stageThemeNames = ['Kitchen', 'Garden', 'Beach', 'Night'];

StageTheme stageThemeAt(int index) => _themes[index % _themes.length];
