import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/level_generator.dart';

void main() {
  test('all 340 levels generate', () {
    final bad = <int>[];
    for (var n = 1; n <= 340; n++) {
      try {
        final level = LevelGenerator.generate(n);
        if (level.surfaces.isEmpty || level.totalPieces <= 0) bad.add(n);
      } catch (_) {
        bad.add(n);
      }
    }
    expect(bad, isEmpty);
  });
}
