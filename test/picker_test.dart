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
  final camDist = math.max(level.radius, 0.2) / math.sin(_fov / 2) * 1.06;
  final q = (p - level.center).rotateY(yaw).rotateX(pitch);
  final depth = camDist - q.z;
  return Offset(
    size.width / 2 + q.x * f / depth,
    size.height / 2 - q.y * f / depth,
  );
}

/// Brute force picking, with no bounding sphere early reject.
int? _referenceExact(
  WoolLevel level,
  Offset point,
  Size size,
  double yaw,
  double pitch,
) {
  final w = size.width;
  final h = size.height;
  if (w == 0 || h == 0) return null;
  final f = (h / 2) / math.tan(_fov / 2);
  final camDist = math.max(level.radius, 0.2) / math.sin(_fov / 2) * 1.06;

  final dx = (point.dx - w / 2) / f;
  final dy = -(point.dy - h / 2) / f;
  var dir = Vec3(dx, dy, -1).normalized;
  var origin = Vec3(0, 0, camDist);

  dir = dir.rotateX(-pitch).rotateY(-yaw);
  origin = origin.rotateX(-pitch).rotateY(-yaw) + level.center;

  final pos = level.positions;
  final ox = origin.x, oy = origin.y, oz = origin.z;
  final rdx = dir.x, rdy = dir.y, rdz = dir.z;
  var bestT = double.infinity;
  int? bestSurface;

  for (var t = 0; t < level.surfaceOfTriangle.length; t++) {
    final surface = level.surfaces[level.surfaceOfTriangle[t]];
    if (!surface.active || surface.isGone) continue;
    final ax = pos[t * 9], ay = pos[t * 9 + 1], az = pos[t * 9 + 2];
    final e1x = pos[t * 9 + 3] - ax;
    final e1y = pos[t * 9 + 4] - ay;
    final e1z = pos[t * 9 + 5] - az;
    final e2x = pos[t * 9 + 6] - ax;
    final e2y = pos[t * 9 + 7] - ay;
    final e2z = pos[t * 9 + 8] - az;
    final px = rdy * e2z - rdz * e2y;
    final py = rdz * e2x - rdx * e2z;
    final pz = rdx * e2y - rdy * e2x;
    final det = e1x * px + e1y * py + e1z * pz;
    if (det < 1e-7) continue;
    final inv = 1 / det;
    final sx = ox - ax, sy = oy - ay, sz = oz - az;
    final u = (sx * px + sy * py + sz * pz) * inv;
    if (u < 0 || u > 1) continue;
    final qx = sy * e1z - sz * e1y;
    final qy = sz * e1x - sx * e1z;
    final qz = sx * e1y - sy * e1x;
    final v = (rdx * qx + rdy * qy + rdz * qz) * inv;
    if (v < 0 || u + v > 1) continue;
    final hit = (e2x * qx + e2y * qy + e2z * qz) * inv;
    if (hit > 0.01 && hit < bestT) {
      bestT = hit;
      bestSurface = surface.id;
    }
  }
  return bestSurface;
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
            d += math.max(level.radius, 0.2) / math.sin(_fov / 2) * 1.06 - q.z;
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

  test('the sphere reject never changes a hit', () {
    const size = Size(400, 700);
    final level = LevelGenerator.generate(8);
    var hits = 0;
    for (final yaw in [0.3, 1.4, 2.7]) {
      for (var gx = 0; gx < 12; gx++) {
        for (var gy = 0; gy < 14; gy++) {
          final point = Offset(20 + gx * 30.0, 40 + gy * 40.0);
          final expected = _referenceExact(level, point, size, yaw, -0.15);
          if (expected == null) continue;
          hits++;
          expect(
            WoolPicker.pick(level, point, size, yaw, -0.15, 1),
            expected,
            reason: 'yaw $yaw at $point',
          );
        }
      }
    }
    expect(hits, greaterThan(100), reason: 'the grid should cover the wool');
  });
}
