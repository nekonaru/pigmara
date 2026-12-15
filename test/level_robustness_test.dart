import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/level_generator.dart';

void main() {
  test('sampled levels are structurally sound', () {
    for (var n = 1; n <= 340; n += 17) {
      final level = LevelGenerator.generate(n);
      final reason = 'level $n';
      expect(level.triangleCount, greaterThan(100), reason: reason);
      expect(level.positions.length, level.triangleCount * 9, reason: reason);
      expect(level.normals.length, level.triangleCount * 9, reason: reason);
      expect(level.surfaces, isNotEmpty, reason: reason);
      expect(level.radius, greaterThan(0.1), reason: reason);

      var pieces = 0;
      for (final surface in level.surfaces) {
        expect(surface.piecesTotal, greaterThan(0), reason: reason);
        expect(surface.triangles, isNotEmpty, reason: reason);
        expect(surface.maxY, greaterThan(surface.minY), reason: reason);
        pieces += surface.piecesTotal;
      }
      expect(pieces, level.totalPieces, reason: reason);

      for (var t = 0; t < level.triangleCount; t++) {
        final sid = level.surfaceOfTriangle[t];
        expect(
          sid,
          inInclusiveRange(0, level.surfaces.length - 1),
          reason: '$reason triangle $t',
        );
        for (var k = 0; k < 9; k++) {
          expect(
            level.positions[t * 9 + k].isFinite,
            isTrue,
            reason: '$reason triangle $t',
          );
          expect(
            level.normals[t * 9 + k].isFinite,
            isTrue,
            reason: '$reason triangle $t',
          );
        }
      }
    }
  });
}
