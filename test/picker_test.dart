import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/core/math3d.dart';
import 'package:pigmara/game/level_generator.dart';
import 'package:pigmara/game/wool_level.dart';
import 'package:pigmara/render/wool_scene.dart';

const double _fov = 42 * math.pi / 180;

/// The same projection the painter uses, written out independently.
Offset _project(WoolLevel level, Vec3 p, Size size, double yaw, double pitch) {
  final f = (size.height / 2) / math.tan(_fov / 2);
  final camDist = math.max(level.radius, 0.2) / math.sin(_fov / 2) * 1.18;
  final q = (p - level.center).rotateY(yaw).rotateX(pitch);
  final depth = camDist - q.z;
  return Offset(
    size.width / 2 + q.x * f / depth,
    size.height / 2 - q.y * f / depth,
  );
}

void main() {
  test('picking agrees with the projected sculpture', () {
    const size = Size(400, 700);
    for (final levelNumber in [1, 3, 8]) {
      final level = LevelGenerator.generate(levelNumber);
      for (final yaw in [0.2, 1.1, 2.4]) {
        const pitch = -0.15;
        // Find the front-most triangle.
        var bestDepth = double.infinity;
        var bestTriangle = -1;
        for (var t = 0; t < level.triangleCount; t++) {
          final surface = level.surfaces[level.surfaceOfTriangle[t]];
          if (!surface.active || surface.isGone) continue;
          var d = 0.0;
          for (var v = 0; v < 3; v++) {
            final p = Vec3(
              level.positions[t * 9 + v * 3],
              level.positions[t * 9 + v * 3 + 1],
              level.positions[t * 9 + v * 3 + 2],
            );
            final q = (p - level.center).rotateY(yaw).rotateX(pitch);
            d += math.max(level.radius, 0.2) / math.sin(_fov / 2) * 1.18 - q.z;
          }
          if (d < bestDepth) {
            bestDepth = d;
            bestTriangle = t;
          }
        }
        expect(bestTriangle, isNot(-1));
        final a = Vec3(
          level.positions[bestTriangle * 9],
          level.positions[bestTriangle * 9 + 1],
          level.positions[bestTriangle * 9 + 2],
        );
        final b = Vec3(
          level.positions[bestTriangle * 9 + 3],
          level.positions[bestTriangle * 9 + 4],
          level.positions[bestTriangle * 9 + 5],
        );
        final c = Vec3(
          level.positions[bestTriangle * 9 + 6],
          level.positions[bestTriangle * 9 + 7],
          level.positions[bestTriangle * 9 + 8],
        );
        final centroid = (a + b + c) * (1 / 3);
        final screen = _project(level, centroid, size, yaw, pitch);
        final picked = WoolPicker.pick(level, screen, size, yaw, pitch, 1);
        expect(
          picked,
          level.surfaceOfTriangle[bestTriangle],
          reason: 'level $levelNumber yaw $yaw',
        );
      }
    }
  });
}
