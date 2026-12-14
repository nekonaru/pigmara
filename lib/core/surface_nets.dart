import 'dart:math' as math;
import 'dart:typed_data';

import 'math3d.dart';

/// Signed distance function: negative inside, positive outside.
typedef Sdf = double Function(Vec3 p);

// Primitives.

double sdSphere(Vec3 p, Vec3 c, double r) => (p - c).length - r;

double sdEllipsoid(Vec3 p, Vec3 c, Vec3 radii) {
  final q = p - c;
  final k0 = Vec3(q.x / radii.x, q.y / radii.y, q.z / radii.z).length;
  final k1 = Vec3(
    q.x / (radii.x * radii.x),
    q.y / (radii.y * radii.y),
    q.z / (radii.z * radii.z),
  ).length;
  if (k1 < 1e-9) return -math.min(radii.x, math.min(radii.y, radii.z));
  return k0 * (k0 - 1.0) / k1;
}

double sdCapsule(Vec3 p, Vec3 a, Vec3 b, double r) {
  final pa = p - a;
  final ba = b - a;
  final h = (pa.dot(ba) / ba.dot(ba)).clamp(0.0, 1.0);
  return (pa - ba * h).length - r;
}

double _sgn(double v) => v < 0 ? -1.0 : (v > 0 ? 1.0 : 0.0);

double sdRoundCone(Vec3 p, Vec3 a, Vec3 b, double r1, double r2) {
  final ba = b - a;
  final l2 = ba.dot(ba);
  final rr = r1 - r2;
  final a2 = l2 - rr * rr;
  final il2 = 1.0 / l2;
  final pa = p - a;
  final y = pa.dot(ba);
  final z = y - l2;
  final xv = pa * l2 - ba * y;
  final x2 = xv.dot(xv);
  final y2 = y * y * l2;
  final z2 = z * z * l2;
  final k = _sgn(rr) * rr * rr * x2;
  if (_sgn(z) * a2 * z2 > k) return math.sqrt(x2 + z2) * il2 - r2;
  if (_sgn(y) * a2 * y2 < k) return math.sqrt(x2 + y2) * il2 - r1;
  return (math.sqrt(x2 * a2 * il2) + y * rr) * il2 - r1;
}

double sdTorus(Vec3 p, Vec3 c, double major, double minor) {
  final q = p - c;
  final a = math.sqrt(q.x * q.x + q.z * q.z) - major;
  return math.sqrt(a * a + q.y * q.y) - minor;
}

double sdRoundBox(Vec3 p, Vec3 c, Vec3 half, double r) {
  final q = p - c;
  final dx = q.x.abs() - half.x + r;
  final dy = q.y.abs() - half.y + r;
  final dz = q.z.abs() - half.z + r;
  final mx = math.max(dx, 0.0);
  final my = math.max(dy, 0.0);
  final mz = math.max(dz, 0.0);
  final outside = math.sqrt(mx * mx + my * my + mz * mz);
  final inside = math.min(math.max(dx, math.max(dy, dz)), 0.0);
  return outside + inside - r;
}

/// Rounded infinite cylinder along Y.
double sdCylinderY(Vec3 p, Vec3 c, double radius, double halfHeight, double r) {
  final q = p - c;
  final dx = math.sqrt(q.x * q.x + q.z * q.z) - radius + r;
  final dy = q.y.abs() - halfHeight + r;
  final mx = math.max(dx, 0.0);
  final my = math.max(dy, 0.0);
  return math.min(math.max(dx, dy), 0.0) + math.sqrt(mx * mx + my * my) - r;
}

double sdCone(Vec3 p, Vec3 c, double radius, double height, bool flip) {
  final q = p - c;
  final y = flip ? q.y : -q.y;
  final t = ((y + height * 0.5) / height).clamp(0.0, 1.0);
  final rad = radius * (1.0 - t);
  final d = math.sqrt(q.x * q.x + q.z * q.z) - rad;
  final dy = (y.abs() - height * 0.5);
  return math.max(d, dy);
}

double sdStar2D(double x, double y, double r, double rf, int n) {
  final an = math.atan2(y, x);
  final bn = math.pi / n;
  var angle = an % (2 * bn) - bn;
  if (angle < 0) angle += 2 * bn;
  final rr = math.sqrt(x * x + y * y);
  final d = math.cos(angle) * rr;
  final h = (math.cos(math.pi / n) / math.cos(angle)).clamp(0.0, 10.0);
  return math.min(r - d, (r * rf - d * h) * 0.5);
}

double smin(double a, double b, double k) {
  final h = (k - (a - b).abs()).clamp(0.0, k) / k;
  return math.min(a, b) - h * h * k * 0.25;
}

double smax(double a, double b, double k) => -smin(-a, -b, k);

/// Low poly mesh produced by the surface nets mesher.
class MeshGeometry {
  final Float32List positions;
  final Float32List normals;
  final Uint32List indices;

  const MeshGeometry(this.positions, this.normals, this.indices);

  int get vertexCount => positions.length ~/ 3;
  int get triangleCount => indices.length ~/ 3;
}

/// Naive surface nets: a compact isosurface extractor that needs no lookup
/// tables and yields evenly shaped low poly quads.
class SurfaceNets {
  static MeshGeometry build(
    Sdf sdf, {
    required Vec3 min,
    required Vec3 max,
    required int resolution,
  }) {
    final sx = (max.x - min.x) / resolution;
    final sy = (max.y - min.y) / resolution;
    final sz = (max.z - min.z) / resolution;

    final nx = resolution + 1;
    final ny = resolution + 1;
    final nz = resolution + 1;
    final samples = Float64List(nx * ny * nz);

    int sampleIndex(int i, int j, int k) => (k * ny + j) * nx + i;

    for (var k = 0; k < nz; k++) {
      final z = min.z + k * sz;
      for (var j = 0; j < ny; j++) {
        final y = min.y + j * sy;
        for (var i = 0; i < nx; i++) {
          samples[sampleIndex(i, j, k)] = sdf(Vec3(min.x + i * sx, y, z));
        }
      }
    }

    final cells = Int32List(resolution * resolution * resolution)
      ..fillRange(0, resolution * resolution * resolution, -1);
    final verts = <double>[];

    int cellIndex(int i, int j, int k) => (k * resolution + j) * resolution + i;

    const cornerOffsets = <List<int>>[
      [0, 0, 0],
      [1, 0, 0],
      [0, 1, 0],
      [1, 1, 0],
      [0, 0, 1],
      [1, 0, 1],
      [0, 1, 1],
      [1, 1, 1],
    ];
    const edges = <List<int>>[
      [0, 1],
      [2, 3],
      [4, 5],
      [6, 7],
      [0, 2],
      [1, 3],
      [4, 6],
      [5, 7],
      [0, 4],
      [1, 5],
      [2, 6],
      [3, 7],
    ];

    for (var k = 0; k < resolution; k++) {
      for (var j = 0; j < resolution; j++) {
        for (var i = 0; i < resolution; i++) {
          final values = List<double>.filled(8, 0);
          for (var c = 0; c < 8; c++) {
            final off = cornerOffsets[c];
            values[c] =
                samples[sampleIndex(i + off[0], j + off[1], k + off[2])];
          }
          var sum = Vec3.zero;
          var crossings = 0;
          for (final e in edges) {
            final a = values[e[0]];
            final b = values[e[1]];
            if ((a < 0) == (b < 0)) continue;
            final t = a / (a - b);
            final pa = cornerOffsets[e[0]];
            final pb = cornerOffsets[e[1]];
            sum += Vec3(
              (pa[0] + (pb[0] - pa[0]) * t) * sx + min.x + i * sx,
              (pa[1] + (pb[1] - pa[1]) * t) * sy + min.y + j * sy,
              (pa[2] + (pb[2] - pa[2]) * t) * sz + min.z + k * sz,
            );
            crossings++;
          }
          if (crossings == 0) continue;
          final v = sum * (1.0 / crossings);
          cells[cellIndex(i, j, k)] = verts.length ~/ 3;
          verts
            ..add(v.x)
            ..add(v.y)
            ..add(v.z);
        }
      }
    }

    final indices = <int>[];

    void addQuad(int a, int b, int c, int d, bool flip) {
      if (a < 0 || b < 0 || c < 0 || d < 0) return;
      if (!flip) {
        indices.addAll([a, b, c, a, c, d]);
      } else {
        indices.addAll([a, c, b, a, d, c]);
      }
    }

    // One quad per sign changing grid edge.
    for (var k = 0; k < nz; k++) {
      for (var j = 0; j < ny; j++) {
        for (var i = 0; i < nx; i++) {
          final v0 = samples[sampleIndex(i, j, k)];
          final inside0 = v0 < 0;
          // Edge along X.
          if (i + 1 < nx && j > 0 && k > 0) {
            final v1 = samples[sampleIndex(i + 1, j, k)];
            if (inside0 != (v1 < 0)) {
              addQuad(
                cells[cellIndex(i, j - 1, k - 1)],
                cells[cellIndex(i, j, k - 1)],
                cells[cellIndex(i, j, k)],
                cells[cellIndex(i, j - 1, k)],
                !inside0,
              );
            }
          }
          // Edge along Y.
          if (j + 1 < ny && i > 0 && k > 0) {
            final v1 = samples[sampleIndex(i, j + 1, k)];
            if (inside0 != (v1 < 0)) {
              addQuad(
                cells[cellIndex(i - 1, j, k - 1)],
                cells[cellIndex(i - 1, j, k)],
                cells[cellIndex(i, j, k)],
                cells[cellIndex(i, j, k - 1)],
                !inside0,
              );
            }
          }
          // Edge along Z.
          if (k + 1 < nz && i > 0 && j > 0) {
            final v1 = samples[sampleIndex(i, j, k + 1)];
            if (inside0 != (v1 < 0)) {
              addQuad(
                cells[cellIndex(i - 1, j - 1, k)],
                cells[cellIndex(i, j - 1, k)],
                cells[cellIndex(i, j, k)],
                cells[cellIndex(i - 1, j, k)],
                !inside0,
              );
            }
          }
        }
      }
    }

    final vertexCount = verts.length ~/ 3;
    final positions = Float32List.fromList(verts);
    final normals = Float32List(vertexCount * 3);
    for (var v = 0; v < vertexCount; v++) {
      final n = _gradient(
        sdf,
        Vec3(positions[v * 3], positions[v * 3 + 1], positions[v * 3 + 2]),
      );
      normals[v * 3] = n.x;
      normals[v * 3 + 1] = n.y;
      normals[v * 3 + 2] = n.z;
    }

    // Orient every triangle so its winding agrees with the outward gradient.
    for (var t = 0; t < indices.length; t += 3) {
      final ia = indices[t], ib = indices[t + 1], ic = indices[t + 2];
      Vec3 p(int idx) => Vec3(
        positions[idx * 3],
        positions[idx * 3 + 1],
        positions[idx * 3 + 2],
      );
      final a = p(ia), b = p(ib), c = p(ic);
      final n = (b - a).cross(c - a);
      final g = _gradient(sdf, (a + b + c) * (1.0 / 3.0));
      if (n.dot(g) < 0) {
        indices[t + 1] = ic;
        indices[t + 2] = ib;
      }
    }

    return MeshGeometry(positions, normals, Uint32List.fromList(indices));
  }

  static Vec3 _gradient(Sdf sdf, Vec3 p) {
    const e = 0.0015;
    final dx = sdf(Vec3(p.x + e, p.y, p.z)) - sdf(Vec3(p.x - e, p.y, p.z));
    final dy = sdf(Vec3(p.x, p.y + e, p.z)) - sdf(Vec3(p.x, p.y - e, p.z));
    final dz = sdf(Vec3(p.x, p.y, p.z + e)) - sdf(Vec3(p.x, p.y, p.z - e));
    return Vec3(dx, dy, dz).normalized;
  }
}
