import 'dart:math' as math;

import '../core/math3d.dart';
import '../core/surface_nets.dart';

/// One primitive piece of a sculpture. The region index is a local color slot.
class ShapePart {
  const ShapePart({required this.sdf, required this.region, this.blend = 0.10});

  final Sdf sdf;
  final int region;
  final double blend;
}

/// A parametric wool sculpture family (cake, cat, heart, ...).
class ShapeFamily {
  const ShapeFamily({
    required this.id,
    required this.name,
    required this.parts,
    required this.extent,
    required this.regionCount,
    this.regionOverride,
    this.resolution = 52,
  });

  final String id;
  final String name;
  final List<ShapePart> parts;
  final Vec3 extent;
  final int regionCount;

  /// Optional remap of the nearest part region into a final region slot.
  final int Function(Vec3 p, Vec3 n, int nearest)? regionOverride;

  final int resolution;

  double sdf(Vec3 p) {
    var d = 1e9;
    for (final part in parts) {
      d = smin(d, part.sdf(p), part.blend);
    }
    return d;
  }

  int regionAt(Vec3 p, Vec3 n) {
    var best = 1e9;
    var region = 0;
    for (final part in parts) {
      final d = part.sdf(p);
      if (d < best) {
        best = d;
        region = part.region;
      }
    }
    return regionOverride?.call(p, n, region) ?? region;
  }
}

Vec3 _v(double x, double y, double z) => Vec3(x, y, z);

double _jitter(math.Random rng, double amount) =>
    (rng.nextDouble() * 2 - 1) * amount;

// ---------------------------------------------------------------------------
// Shape families. Each builder receives a random source for small variations.

ShapeFamily cake(math.Random rng) {
  final tilt = _jitter(rng, 0.06);
  return ShapeFamily(
    id: 'cake',
    name: 'Cake',
    extent: _v(1.0, 1.05, 1.0),
    regionCount: 4,
    parts: [
      ShapePart(
        sdf: (p) => sdCylinderY(p, _v(0, -0.18, 0), 0.60, 0.30, 0.14),
        region: 0,
        blend: 0.16,
      ),
      ShapePart(
        sdf: (p) => sdTorus(p, _v(0, 0.12, 0), 0.52, 0.14),
        region: 1,
        blend: 0.12,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, 0.22, 0), _v(0.55, 0.14, 0.55)),
        region: 1,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.02, 0.42 + tilt, 0.0), 0.15),
        region: 2,
        blend: 0.05,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(-0.48, 0.10, 0.30), _v(-0.50, -0.12, 0.32), 0.075),
        region: 1,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(0.40, 0.12, -0.34), _v(0.42, -0.10, -0.36), 0.07),
        region: 1,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(0.14, 0.10, 0.50), _v(0.16, -0.14, 0.52), 0.065),
        region: 1,
      ),
    ],
    regionOverride: (p, n, nearest) {
      if (nearest == 0) {
        // Sponge gets alternating stripes by angle.
        final a = math.atan2(p.z, p.x);
        return a > 0 ? 0 : 3;
      }
      return nearest;
    },
  );
}

ShapeFamily cat(math.Random rng) {
  final earTilt = 0.24 + _jitter(rng, 0.05);
  return ShapeFamily(
    id: 'cat',
    name: 'Kitty',
    extent: _v(0.95, 1.1, 0.9),
    regionCount: 5,
    parts: [
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, -0.22, 0), _v(0.42, 0.46, 0.38)),
        region: 0,
        blend: 0.18,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.38, 0.10), 0.40),
        region: 0,
        blend: 0.16,
      ),
      ShapePart(
        sdf: (p) => sdRoundCone(
          p,
          _v(-earTilt, 0.62, 0.02),
          _v(-0.30, 0.90, 0.06),
          0.16,
          0.03,
        ),
        region: 1,
        blend: 0.08,
      ),
      ShapePart(
        sdf: (p) => sdRoundCone(
          p,
          _v(earTilt, 0.62, 0.02),
          _v(0.30, 0.90, 0.06),
          0.16,
          0.03,
        ),
        region: 1,
        blend: 0.08,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, 0.30, 0.42), _v(0.20, 0.14, 0.12)),
        region: 2,
        blend: 0.08,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.34, 0.52), 0.055),
        region: 3,
        blend: 0.03,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(0.32, -0.42, -0.12), _v(0.58, -0.08, -0.22), 0.085),
        region: 4,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.20, -0.56, 0.18), 0.12),
        region: 2,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.20, -0.56, 0.18), 0.12),
        region: 2,
        blend: 0.06,
      ),
    ],
    regionOverride: (p, n, nearest) {
      if (nearest == 0 && p.y < -0.35) {
        // Belly patch at the bottom of the body.
        if (p.z > 0.1) return 2;
      }
      return nearest;
    },
  );
}

ShapeFamily heart(math.Random rng) {
  final spread = 0.26 + _jitter(rng, 0.03);
  return ShapeFamily(
    id: 'heart',
    name: 'Heart',
    extent: _v(0.95, 0.95, 0.6),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-spread, 0.22, 0), 0.40),
        region: 0,
        blend: 0.14,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(spread, 0.22, 0), 0.40),
        region: 0,
        blend: 0.14,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, -0.28, 0), 0.36),
        region: 1,
        blend: 0.18,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(-0.12, 0.30, 0.30), _v(0.12, 0.05, 0.05)),
        region: 2,
        blend: 0.04,
      ),
    ],
    regionOverride: (p, n, nearest) {
      if (nearest == 0 && p.y < 0.05) return 1;
      return nearest;
    },
  );
}

ShapeFamily star(math.Random rng) {
  final spin = _jitter(rng, 0.10);
  return ShapeFamily(
    id: 'star',
    name: 'Star',
    extent: _v(0.95, 0.95, 0.55),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) {
          final q = _v(p.x, p.y, 0).rotateY(spin);
          final d2 = sdStar2D(q.x, q.y, 0.78, 0.45, 5);
          final dz = p.z.abs() - 0.22;
          final mx = math.max(d2, 0.0);
          final mz = math.max(dz, 0.0);
          return math.min(math.max(d2, dz), 0.0) +
              math.sqrt(mx * mx + mz * mz) -
              0.10;
        },
        region: 0,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0, 0.16), 0.20),
        region: 1,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, -0.02, -0.20), 0.14),
        region: 2,
        blend: 0.08,
      ),
    ],
  );
}

ShapeFamily mushroom(math.Random rng) {
  final lean = _jitter(rng, 0.05);
  return ShapeFamily(
    id: 'mushroom',
    name: 'Mushroom',
    extent: _v(0.9, 0.95, 0.9),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) => sdCapsule(p, _v(0, -0.55, 0), _v(lean, 0.02, 0), 0.22),
        region: 0,
        blend: 0.12,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, 0.18, 0), _v(0.62, 0.34, 0.62)),
        region: 1,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.28, 0.34, 0.30), 0.085),
        region: 2,
        blend: 0.03,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.30, 0.30, 0.18), 0.07),
        region: 2,
        blend: 0.03,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.02, 0.40, -0.28), 0.065),
        region: 2,
        blend: 0.03,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(-0.42, -0.52, 0.05), _v(-0.55, -0.38, 0.08), 0.07),
        region: 0,
      ),
    ],
  );
}

ShapeFamily donut(math.Random rng) {
  final twist = _jitter(rng, 0.08);
  return ShapeFamily(
    id: 'donut',
    name: 'Donut',
    extent: _v(0.95, 0.75, 0.95),
    regionCount: 4,
    parts: [
      ShapePart(sdf: (p) => sdTorus(p, _v(0, -0.04, 0), 0.46, 0.32), region: 0),
      ShapePart(
        sdf: (p) => sdTorus(p.rotateY(twist), _v(0, 0.10, 0), 0.46, 0.24),
        region: 1,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.38, 0.28, 0.32), 0.06),
        region: 2,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.20, 0.32, 0.40), 0.06),
        region: 3,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.05, 0.30, -0.44), 0.06),
        region: 2,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdCapsule(
          p,
          _v(-0.40, -0.12, -0.28),
          _v(-0.46, -0.26, -0.30),
          0.09,
        ),
        region: 1,
      ),
    ],
  );
}

ShapeFamily cloud(math.Random rng) {
  final wobble = _jitter(rng, 0.04);
  return ShapeFamily(
    id: 'cloud',
    name: 'Cloud',
    extent: _v(1.0, 0.8, 0.8),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0, 0), 0.46),
        region: 0,
        blend: 0.2,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.42, -0.10, 0.02), 0.32 + wobble),
        region: 0,
        blend: 0.2,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.44, -0.06, 0.0), 0.34),
        region: 0,
        blend: 0.2,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.10, 0.26, -0.04), 0.30),
        region: 0,
        blend: 0.2,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.14, -0.30, 0.30), 0.05),
        region: 1,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.12, -0.34, 0.30), 0.05),
        region: 2,
        blend: 0.02,
      ),
    ],
  );
}

ShapeFamily flower(math.Random rng) {
  final petals = 6;
  final parts = <ShapePart>[
    ShapePart(
      sdf: (p) => sdSphere(p, _v(0, 0, 0.10), 0.28),
      region: 0,
      blend: 0.1,
    ),
  ];
  for (var i = 0; i < petals; i++) {
    final a = i * 2 * math.pi / petals;
    parts.add(
      ShapePart(
        sdf: (p) => sdEllipsoid(
          p,
          _v(math.cos(a) * 0.42, math.sin(a) * 0.42, 0.0),
          _v(0.26, 0.16, 0.14),
        ),
        region: 1 + (i % 2),
        blend: 0.10,
      ),
    );
  }
  parts.add(
    ShapePart(
      sdf: (p) =>
          sdCapsule(p, _v(0.05, -0.30, -0.05), _v(0.35, -0.70, -0.10), 0.06),
      region: 3,
    ),
  );
  return ShapeFamily(
    id: 'flower',
    name: 'Flower',
    extent: _v(0.9, 0.95, 0.7),
    regionCount: 4,
    parts: parts,
  );
}

ShapeFamily iceCream(math.Random rng) {
  final tilt = _jitter(rng, 0.08);
  return ShapeFamily(
    id: 'icecream',
    name: 'Ice Cream',
    extent: _v(0.8, 1.15, 0.8),
    regionCount: 4,
    parts: [
      ShapePart(
        sdf: (p) => sdCone(p, _v(0, -0.42, 0), 0.38, 0.62, true),
        region: 0,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.10, 0), 0.34),
        region: 1,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(tilt, 0.42, 0.04), 0.27),
        region: 2,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(tilt * 0.5, 0.66, 0.02), 0.10),
        region: 3,
        blend: 0.04,
      ),
    ],
  );
}

ShapeFamily bunny(math.Random rng) {
  final earLean = _jitter(rng, 0.06);
  return ShapeFamily(
    id: 'bunny',
    name: 'Bunny',
    extent: _v(0.85, 1.15, 0.85),
    regionCount: 4,
    parts: [
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, -0.28, 0), _v(0.40, 0.42, 0.36)),
        region: 0,
        blend: 0.16,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.26, 0.06), 0.34),
        region: 0,
        blend: 0.14,
      ),
      ShapePart(
        sdf: (p) => sdRoundCone(
          p,
          _v(-0.13, 0.48, 0),
          _v(-0.22 - earLean, 0.92, 0.02),
          0.11,
          0.05,
        ),
        region: 1,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdRoundCone(
          p,
          _v(0.13, 0.48, 0),
          _v(0.20 + earLean, 0.94, 0.02),
          0.11,
          0.05,
        ),
        region: 1,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.22, 0.34), 0.07),
        region: 2,
        blend: 0.03,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.24, -0.58, 0.14), 0.14),
        region: 3,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.24, -0.58, 0.14), 0.14),
        region: 3,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, -0.34, -0.38), 0.11),
        region: 1,
        blend: 0.05,
      ),
    ],
  );
}

ShapeFamily bear(math.Random rng) {
  final muzzle = 0.30 + _jitter(rng, 0.02);
  return ShapeFamily(
    id: 'bear',
    name: 'Bear',
    extent: _v(0.9, 1.05, 0.9),
    regionCount: 4,
    parts: [
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, -0.30, 0), _v(0.42, 0.40, 0.38)),
        region: 0,
        blend: 0.16,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.22, 0.06), 0.36),
        region: 0,
        blend: 0.14,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.26, 0.50, 0.0), 0.15),
        region: 1,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.26, 0.50, 0.0), 0.15),
        region: 1,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, 0.14, muzzle), _v(0.19, 0.13, 0.12)),
        region: 2,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.20, muzzle + 0.10), 0.06),
        region: 3,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.22, -0.60, 0.16), 0.13),
        region: 2,
        blend: 0.05,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.22, -0.60, 0.16), 0.13),
        region: 2,
        blend: 0.05,
      ),
    ],
  );
}

ShapeFamily duck(math.Random rng) {
  final tail = _jitter(rng, 0.04);
  return ShapeFamily(
    id: 'duck',
    name: 'Duck',
    extent: _v(0.95, 0.95, 0.9),
    regionCount: 4,
    parts: [
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, -0.20, 0), _v(0.46, 0.36, 0.40)),
        region: 0,
        blend: 0.16,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0.28, 0.18), 0.30),
        region: 0,
        blend: 0.12,
      ),
      ShapePart(
        sdf: (p) =>
            sdRoundCone(p, _v(0, 0.22, 0.42), _v(0, 0.16, 0.62), 0.10, 0.03),
        region: 1,
        blend: 0.04,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0.36, -0.22, 0.0), _v(0.10, 0.24, 0.22)),
        region: 2,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(-0.36, -0.22, 0.0), _v(0.10, 0.24, 0.22)),
        region: 2,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) => sdCapsule(p, _v(0, -0.52, 0.12), _v(0, -0.62, 0.30), 0.05),
        region: 3,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(0.12, -0.52, 0.10), _v(0.12, -0.62, 0.28), 0.05),
        region: 3,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(-0.12, -0.52, 0.10), _v(-0.12, -0.62, 0.28), 0.05),
        region: 3,
      ),
      ShapePart(
        sdf: (p) => sdCapsule(
          p,
          _v(0.0, -0.10, -0.36),
          _v(0.0, 0.10 + tail, -0.52),
          0.10,
        ),
        region: 0,
      ),
    ],
  );
}

ShapeFamily strawberry(math.Random rng) {
  final lean = _jitter(rng, 0.05);
  final seedRng = math.Random(17);
  final bodyCenter = _v(0, -0.12, 0);
  final bodyRadii = _v(0.55, 0.62, 0.50);
  final parts = <ShapePart>[
    ShapePart(
      sdf: (p) => sdEllipsoid(p, bodyCenter, bodyRadii),
      region: 0,
      blend: 0.12,
    ),
    ShapePart(
      sdf: (p) => sdEllipsoid(p, _v(0, 0.44, 0), _v(0.42, 0.13, 0.40)),
      region: 1,
      blend: 0.08,
    ),
    ShapePart(
      sdf: (p) =>
          sdCapsule(p, _v(0, 0.48, 0), _v(0.02 + lean, 0.64, 0.03), 0.055),
      region: 2,
    ),
  ];
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    parts.add(
      ShapePart(
        sdf: (p) => sdEllipsoid(
          p,
          _v(math.cos(a) * 0.32, 0.47, math.sin(a) * 0.32),
          _v(0.17, 0.06, 0.12),
        ),
        region: 1,
        blend: 0.04,
      ),
    );
  }
  for (var i = 0; i < 10; i++) {
    final a = seedRng.nextDouble() * math.pi * 2;
    final v = (seedRng.nextDouble() - 0.5) * 1.4;
    final y = -0.12 + v * bodyRadii.y;
    final ring = math.sqrt(math.max(0.05, 1 - v * v));
    final sx = math.cos(a) * bodyRadii.x * ring;
    final sz = math.sin(a) * bodyRadii.z * ring;
    parts.add(
      ShapePart(
        sdf: (p) => sdSphere(p, _v(sx, y, sz), 0.028),
        region: 3,
        blend: 0.01,
      ),
    );
  }
  return ShapeFamily(
    id: 'strawberry',
    name: 'Strawberry',
    extent: _v(0.8, 0.9, 0.8),
    regionCount: 4,
    parts: parts,
  );
}

ShapeFamily frog(math.Random rng) {
  final eye = 0.30 + _jitter(rng, 0.03);
  return ShapeFamily(
    id: 'frog',
    name: 'Frog',
    extent: _v(0.95, 0.85, 0.9),
    regionCount: 4,
    parts: [
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, -0.12, 0), _v(0.58, 0.42, 0.48)),
        region: 0,
        blend: 0.16,
      ),
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(0, -0.20, 0.30), _v(0.34, 0.24, 0.18)),
        region: 1,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-eye, 0.30, 0.10), 0.17),
        region: 2,
        blend: 0.08,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(eye, 0.30, 0.10), 0.17),
        region: 2,
        blend: 0.08,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-eye, 0.36, 0.22), 0.085),
        region: 3,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(eye, 0.36, 0.22), 0.085),
        region: 3,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(-0.28, -0.02, 0.40), _v(0.28, -0.02, 0.40), 0.02),
        region: 2,
        blend: 0.01,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(-0.40, -0.42, 0.10), _v(-0.58, -0.48, 0.22), 0.11),
        region: 0,
        blend: 0.06,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(0.40, -0.42, 0.10), _v(0.58, -0.48, 0.22), 0.11),
        region: 0,
        blend: 0.06,
      ),
    ],
  );
}

ShapeFamily moon(math.Random rng) {
  final cut = 0.26 + _jitter(rng, 0.03);
  final bodyCenter = _v(-0.14, 0.0, 0);
  const bodyRadius = 0.64;
  Vec3 onSurface(Vec3 dir) => bodyCenter + dir.normalized * bodyRadius;
  return ShapeFamily(
    id: 'moon',
    name: 'Moon',
    extent: _v(0.9, 0.95, 0.7),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) => smax(
          sdSphere(p, bodyCenter, bodyRadius),
          -sdSphere(p, _v(cut, 0.18, 0.10), 0.56),
          0.06,
        ),
        region: 0,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, onSurface(_v(-0.2, 0.4, 1)), 0.10),
        region: 1,
        blend: 0.01,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, onSurface(_v(-0.1, -0.5, 0.9)), 0.07),
        region: 1,
        blend: 0.01,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.5, 0.5, 0), 0.06),
        region: 2,
        blend: 0.01,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.66, 0.22, 0), 0.045),
        region: 2,
        blend: 0.01,
      ),
    ],
  );
}

ShapeFamily planet(math.Random rng) {
  final tilt = 0.3 + _jitter(rng, 0.06);
  return ShapeFamily(
    id: 'planet',
    name: 'Planet',
    extent: _v(1.0, 0.8, 1.0),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0, 0, 0), 0.45),
        region: 0,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdTorus(p.rotateX(-tilt), Vec3.zero, 0.64, 0.085),
        region: 1,
        blend: 0.04,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.62, 0.42, 0.2), 0.10),
        region: 2,
        blend: 0.03,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.2, 0.3, 0.35), 0.07),
        region: 2,
        blend: 0.02,
      ),
    ],
  );
}

ShapeFamily ghost(math.Random rng) {
  final lean = _jitter(rng, 0.05);
  return ShapeFamily(
    id: 'ghost',
    name: 'Ghost',
    extent: _v(0.75, 0.95, 0.75),
    regionCount: 3,
    parts: [
      ShapePart(
        sdf: (p) => sdEllipsoid(p, _v(lean, 0.10, 0), _v(0.40, 0.48, 0.34)),
        region: 0,
        blend: 0.12,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.22, -0.42, 0), 0.17),
        region: 0,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.0, -0.46, 0), 0.17),
        region: 0,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.22, -0.42, 0), 0.17),
        region: 0,
        blend: 0.10,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.14, 0.20, 0.26), 0.075),
        region: 1,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.14, 0.20, 0.26), 0.075),
        region: 1,
        blend: 0.02,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(-0.24, 0.04, 0.24), 0.05),
        region: 2,
        blend: 0.01,
      ),
      ShapePart(
        sdf: (p) => sdSphere(p, _v(0.24, 0.04, 0.24), 0.05),
        region: 2,
        blend: 0.01,
      ),
      ShapePart(
        sdf: (p) =>
            sdCapsule(p, _v(-0.36, 0.02, 0), _v(-0.52, 0.06, 0.1), 0.07),
        region: 0,
        blend: 0.05,
      ),
      ShapePart(
        sdf: (p) => sdCapsule(p, _v(0.36, 0.02, 0), _v(0.52, 0.06, 0.1), 0.07),
        region: 0,
        blend: 0.05,
      ),
    ],
  );
}

ShapeFamily sun(math.Random rng) {
  final parts = <ShapePart>[
    ShapePart(sdf: (p) => sdSphere(p, Vec3.zero, 0.42), region: 0, blend: 0.08),
  ];
  for (var i = 0; i < 8; i++) {
    final a = i * 2 * math.pi / 8;
    final dir = _v(math.cos(a), math.sin(a), 0);
    parts.add(
      ShapePart(
        sdf: (p) => sdRoundCone(p, dir * 0.46, dir * 0.76, 0.10, 0.03),
        region: 1,
        blend: 0.04,
      ),
    );
  }
  parts.add(
    ShapePart(
      sdf: (p) => sdSphere(p, _v(-0.16, -0.02, 0.34), 0.055),
      region: 2,
      blend: 0.01,
    ),
  );
  parts.add(
    ShapePart(
      sdf: (p) => sdSphere(p, _v(0.16, -0.02, 0.34), 0.055),
      region: 2,
      blend: 0.01,
    ),
  );
  return ShapeFamily(
    id: 'sun',
    name: 'Sun',
    extent: _v(0.9, 0.9, 0.6),
    regionCount: 3,
    parts: parts,
  );
}

/// All families in a stable order. More families unlock more visual variety.
final List<ShapeFamily Function(math.Random)> shapeFamilyBuilders = [
  cake,
  cat,
  heart,
  star,
  mushroom,
  donut,
  cloud,
  flower,
  iceCream,
  bunny,
  bear,
  duck,
  strawberry,
  frog,
  moon,
  planet,
  ghost,
  sun,
];

final List<String> shapeFamilyIds = [
  'cake',
  'cat',
  'heart',
  'star',
  'mushroom',
  'donut',
  'cloud',
  'flower',
  'icecream',
  'bunny',
  'bear',
  'duck',
  'strawberry',
  'frog',
  'moon',
  'planet',
  'ghost',
  'sun',
];
