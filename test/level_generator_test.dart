import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/level_generator.dart';

void main() {
  test('generates a valid first level', () {
    final watch = Stopwatch()..start();
    final level = LevelGenerator.generate(1);
    watch.stop();
    // ignore: avoid_print
    print(
      'level 1: ${level.surfaces.length} surfaces, '
      '${level.totalPieces} pieces, ${level.triangleCount} triangles, '
      '${watch.elapsedMilliseconds} ms',
    );
    expect(level.surfaces, isNotEmpty);
    expect(level.totalPieces, greaterThan(0));
    expect(level.positions.length, level.triangleCount * 9);
    expect(level.surfaceOfTriangle.length, level.triangleCount);
    for (final s in level.surfaces) {
      expect(s.triangles, isNotEmpty);
      expect(s.piecesTotal, greaterThan(0));
    }
  });

  test('generates many levels without errors', () {
    for (final n in [2, 5, 10, 50, 100, 200, 340]) {
      final level = LevelGenerator.generate(n);
      expect(level.totalPieces, greaterThan(0), reason: 'level $n');
      expect(level.surfaces.length, greaterThan(1), reason: 'level $n');
    }
  });

  test('async generation matches the synchronous cache', () async {
    final level = await LevelGenerator.generateAsync(3);
    expect(level.number, 3);
    expect(level.surfaces, isNotEmpty);
    expect(identical(LevelGenerator.generate(3), level), isTrue);
  });
}
