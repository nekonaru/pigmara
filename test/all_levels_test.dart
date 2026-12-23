import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/level_generator.dart';

void main() {
  test('all 340 levels generate and use their full palette', () {
    final bad = <int>[];
    final fewColors = <int>[];
    for (var n = 1; n <= 340; n++) {
      try {
        final level = LevelGenerator.generate(n);
        if (level.surfaces.isEmpty || level.totalPieces <= 0) bad.add(n);
        final actual = level.surfaces.map((s) => s.colorId).toSet().length;
        if (actual != specForLevel(n).colorCount) fewColors.add(n);
      } catch (_) {
        bad.add(n);
      }
    }
    expect(bad, isEmpty);
    expect(
      fewColors,
      isEmpty,
      reason: 'every level should show as many colors as its spec asks for',
    );
  });
}
