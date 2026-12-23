import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import '../core/math3d.dart';
import '../core/surface_nets.dart';
import 'palette.dart';
import 'shape_families.dart';
import 'wool_level.dart';

/// Static description of a level, cheap to compute for any level number.
class LevelSpec {
  const LevelSpec({
    required this.number,
    required this.levelType,
    required this.colorCount,
    required this.targetPieces,
    required this.lockedColumns,
    required this.shapeId,
    required this.shapeName,
  });

  final int number;

  /// 0 easy, 1 hard, 2 crazy.
  final int levelType;
  final int colorCount;
  final int targetPieces;
  final int lockedColumns;
  final String shapeId;
  final String shapeName;
}

LevelSpec specForLevel(int number) {
  final n = math.max(1, number);
  final levelType = n % 10 == 0 ? 2 : (n % 5 == 0 ? 1 : 0);
  final colorCount = (4 + ((n - 1) ~/ 30)).clamp(4, 10);
  final base = 12 + (n - 1) * 0.58;
  final typeFactor = [1.0, 1.12, 1.25][levelType];
  final targetPieces = (base * typeFactor).round().clamp(12, 240);
  final lockedColumns = levelType == 2 ? 2 : (levelType == 1 ? 1 : 0);
  final shapeIndex = (n - 1) % shapeFamilyIds.length;
  return LevelSpec(
    number: n,
    levelType: levelType,
    colorCount: colorCount,
    targetPieces: targetPieces,
    lockedColumns: lockedColumns,
    shapeId: shapeFamilyIds[shapeIndex],
    shapeName: _shapeDisplayName(shapeFamilyIds[shapeIndex]),
  );
}

String _shapeDisplayName(String id) {
  switch (id) {
    case 'cake':
      return 'Cake';
    case 'cat':
      return 'Kitty';
    case 'heart':
      return 'Heart';
    case 'star':
      return 'Star';
    case 'mushroom':
      return 'Mushroom';
    case 'donut':
      return 'Donut';
    case 'cloud':
      return 'Cloud';
    case 'flower':
      return 'Flower';
    case 'icecream':
      return 'Ice Cream';
    case 'bunny':
      return 'Bunny';
    case 'bear':
      return 'Bear';
    case 'strawberry':
      return 'Strawberry';
    case 'frog':
      return 'Frog';
    case 'moon':
      return 'Moon';
    case 'planet':
      return 'Planet';
    case 'ghost':
      return 'Ghost';
    case 'sun':
      return 'Sun';
    default:
      return 'Duck';
  }
}

class _UnionFind {
  _UnionFind(this.count) : _parent = List<int>.generate(count, (i) => i);

  final List<int> _parent;
  final int count;

  int find(int x) {
    var r = x;
    while (_parent[r] != r) {
      r = _parent[r];
    }
    while (_parent[x] != r) {
      final next = _parent[x];
      _parent[x] = r;
      x = next;
    }
    return r;
  }

  void union(int a, int b) {
    final ra = find(a);
    final rb = find(b);
    if (ra != rb) _parent[rb] = ra;
  }
}

class _Patch {
  _Patch(this.triangles, this.region, this.center, this.radius);

  final List<int> triangles;
  final int region;
  final Vec3 center;
  final double radius;
  int pieces = 1;
  int colorId = 0;
}

/// Builds full 3D levels from their number. Deterministic and cached.
class LevelGenerator {
  static final Map<int, WoolLevel> _cache = {};
  static const int _cacheLimit = 6;

  static WoolLevel generate(int number) {
    final cached = _cache[number];
    if (cached != null) return cached;
    final level = _build(number);
    if (_cache.length >= _cacheLimit) {
      _cache.remove(_cache.keys.first);
    }
    _cache[number] = level;
    return level;
  }

  static void clearCache() => _cache.clear();

  /// Puts an already generated level into the cache.
  static void store(WoolLevel level) {
    if (_cache.length >= _cacheLimit) {
      _cache.remove(_cache.keys.first);
    }
    _cache[level.number] = level;
  }

  /// Builds a level off the UI isolate so the screen keeps animating.
  static Future<WoolLevel> generateAsync(int number) async {
    final cached = _cache[number];
    if (cached != null) return cached;
    final level = await Isolate.run(() => _build(number));
    store(level);
    return level;
  }

  /// Warms the cache for an upcoming level, best effort.
  static void prefetch(int number) {
    if (_cache.containsKey(number)) return;
    Isolate.run(() => _build(number))
        .then<void>((level) => store(level))
        .catchError((Object _) {});
  }

  static WoolLevel _build(int number) {
    final spec = specForLevel(number);
    final rng = math.Random(number * 7919 + 1013);
    final familyIndex = shapeFamilyIds.indexOf(spec.shapeId);
    final family = shapeFamilyBuilders[familyIndex](rng);

    final geometry = SurfaceNets.build(
      family.sdf,
      min: -family.extent,
      max: family.extent,
      resolution: family.resolution,
    );

    final triCount = geometry.indices.length ~/ 3;
    final centroids = List<Vec3>.filled(triCount, Vec3.zero);
    final triangleNormals = List<Vec3>.filled(triCount, Vec3.zero);
    final regions = Int32List(triCount);
    for (var t = 0; t < triCount; t++) {
      final a = _vertex(geometry, geometry.indices[t * 3]);
      final b = _vertex(geometry, geometry.indices[t * 3 + 1]);
      final c = _vertex(geometry, geometry.indices[t * 3 + 2]);
      final centroid = (a + b + c) * (1.0 / 3.0);
      final n = (b - a).cross(c - a).normalized;
      centroids[t] = centroid;
      triangleNormals[t] = n;
      regions[t] = family.regionAt(centroid, n);
    }

    // Connected components inside each color region.
    final uf = _UnionFind(triCount);
    final edgeOwner = <int, int>{};
    for (var t = 0; t < triCount; t++) {
      final a = geometry.indices[t * 3];
      final b = geometry.indices[t * 3 + 1];
      final c = geometry.indices[t * 3 + 2];
      for (final e in [
        <int>[a, b],
        <int>[b, c],
        <int>[c, a],
      ]) {
        final lo = math.min(e[0], e[1]);
        final hi = math.max(e[0], e[1]);
        final key = lo * 1000003 + hi;
        final owner = edgeOwner[key];
        if (owner == null) {
          edgeOwner[key] = t;
        } else if (regions[owner] == regions[t]) {
          uf.union(owner, t);
        }
      }
    }

    final groups = <int, List<int>>{};
    for (var t = 0; t < triCount; t++) {
      final key = regions[t] * 10000019 + uf.find(t);
      groups.putIfAbsent(key, () => <int>[]).add(t);
    }

    final patches = <_Patch>[];
    for (final tris in groups.values) {
      var center = Vec3.zero;
      for (final t in tris) {
        center += centroids[t];
      }
      center = center * (1.0 / tris.length);
      var maxR = 0.0;
      for (final t in tris) {
        maxR = math.max(maxR, (centroids[t] - center).length);
      }
      patches.add(_Patch(tris, regions[tris.first], center, maxR));
    }
    patches.sort((a, b) => b.triangles.length.compareTo(a.triangles.length));

    // Enough patches for every color: split the largest ones in half along
    // their widest axis. Otherwise small patches share one accent color and
    // the level ends up with far fewer colors than its spec.
    while (patches.length < spec.colorCount) {
      patches.sort((a, b) => b.triangles.length.compareTo(a.triangles.length));
      final big = patches.removeAt(0);
      if (big.triangles.length < 2) {
        patches.add(big);
        break;
      }
      double spread(double Function(Vec3) axis) {
        var lo = double.infinity;
        var hi = -double.infinity;
        for (final t in big.triangles) {
          final v = axis(centroids[t]);
          lo = math.min(lo, v);
          hi = math.max(hi, v);
        }
        return hi - lo;
      }

      final axes = <double Function(Vec3)>[(p) => p.x, (p) => p.y, (p) => p.z];
      final axis = axes.reduce((a, b) => spread(a) >= spread(b) ? a : b);
      final tris = List<int>.of(big.triangles)
        ..sort((a, b) => axis(centroids[a]).compareTo(axis(centroids[b])));
      final mid = tris.length ~/ 2;
      for (final half in [tris.sublist(0, mid), tris.sublist(mid)]) {
        var c = Vec3.zero;
        for (final t in half) {
          c += centroids[t];
        }
        c = c * (1.0 / half.length);
        var r = 0.0;
        for (final t in half) {
          r = math.max(r, (centroids[t] - c).length);
        }
        patches.add(_Patch(half, big.region, c, r));
      }
    }
    patches.sort((a, b) => b.triangles.length.compareTo(a.triangles.length));

    // A hue-spaced palette: pick colors far apart on the wheel instead of
    // neighbors that look almost the same.
    final wheel =
        <int>[
          for (var i = 0; i < woolPalette.length; i++)
            if (_saturation(woolPalette[i].argb) >= 0.25) i,
        ]..sort(
          (a, b) =>
              _hue(woolPalette[a].argb).compareTo(_hue(woolPalette[b].argb)),
        );
    final start = rng.nextInt(wheel.length);
    final colors = <int>[];
    for (var i = 0; i < spec.colorCount; i++) {
      var index =
          ((start + i * wheel.length / spec.colorCount).floor()) % wheel.length;
      while (colors.contains(wheel[index])) {
        index = (index + 1) % wheel.length;
      }
      colors.add(wheel[index]);
    }
    for (var i = 0; i < patches.length; i++) {
      patches[i].colorId = colors[i % colors.length];
    }

    // Distribute the yarn piece budget across patches.
    final totalWeight = patches.fold<int>(
      0,
      (sum, p) => sum + p.triangles.length,
    );
    var assigned = 0;
    for (final patch in patches) {
      final share = patch.triangles.length / totalWeight;
      final pieces = math.max(1, (spec.targetPieces * share * 2.2).round());
      patch.pieces = pieces;
      assigned += pieces;
    }
    var guard = 0;
    while (assigned > spec.targetPieces && guard < 100000) {
      guard++;
      _Patch? biggest;
      for (final p in patches) {
        if (p.pieces > 1 && (biggest == null || p.pieces > biggest.pieces)) {
          biggest = p;
        }
      }
      if (biggest == null) break;
      biggest.pieces--;
      assigned--;
    }

    // Triangle positions, growable because inner twins append triangles.
    final pos = <double>[];
    final nrm = <double>[];
    final triSurface = <int>[];
    for (var t = 0; t < triCount; t++) {
      for (var v = 0; v < 3; v++) {
        final vi = geometry.indices[t * 3 + v];
        pos
          ..add(geometry.positions[vi * 3])
          ..add(geometry.positions[vi * 3 + 1])
          ..add(geometry.positions[vi * 3 + 2]);
        nrm
          ..add(geometry.normals[vi * 3])
          ..add(geometry.normals[vi * 3 + 1])
          ..add(geometry.normals[vi * 3 + 2]);
      }
      triSurface.add(-1);
    }

    final surfaces = <WoolSurface>[];
    for (var i = 0; i < patches.length; i++) {
      final patch = patches[i];
      var minY = double.infinity;
      var maxY = -double.infinity;
      for (final t in patch.triangles) {
        for (var v = 0; v < 3; v++) {
          final y = pos[t * 9 + v * 3 + 1];
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
      final surface = WoolSurface(
        id: i,
        colorId: patch.colorId,
        triangles: patch.triangles,
        piecesTotal: patch.pieces,
        center: patch.center,
        radius: patch.radius,
        minY: minY,
        maxY: maxY,
      );
      for (final t in patch.triangles) {
        triSurface[t] = i;
      }
      surfaces.add(surface);
    }

    final meshCenter = _meshCenter(geometry);

    // Inner layer twins: a second color hiding under some outer patches.
    if (number >= 8) {
      final twinCount = math.min(4, 1 + number ~/ 25);
      final candidates = surfaces.where((s) => s.triangles.length > 24).toList()
        ..sort((a, b) => b.triangles.length.compareTo(a.triangles.length));
      final chosen = <WoolSurface>[];
      for (
        var i = 0;
        i < candidates.length && chosen.length < twinCount;
        i += 3
      ) {
        chosen.add(candidates[i]);
      }
      var nextId = surfaces.length;
      for (var i = 0; i < chosen.length; i++) {
        final outer = chosen[i];
        final innerColor =
            colors[(colors.indexOf(outer.colorId) + 1 + i) % colors.length];
        final twinTris = <int>[];
        for (final t in outer.triangles) {
          final n = triangleNormals[t];
          for (var v = 0; v < 3; v++) {
            final p = Vec3(
              pos[t * 9 + v * 3],
              pos[t * 9 + v * 3 + 1],
              pos[t * 9 + v * 3 + 2],
            );
            final q = meshCenter + (p - meshCenter) * 0.94 - n * 0.012;
            pos
              ..add(q.x)
              ..add(q.y)
              ..add(q.z);
            nrm
              ..add(nrm[t * 9 + v * 3])
              ..add(nrm[t * 9 + v * 3 + 1])
              ..add(nrm[t * 9 + v * 3 + 2]);
          }
          twinTris.add(triSurface.length);
          triSurface.add(nextId);
        }
        final twin = WoolSurface(
          id: nextId,
          colorId: innerColor,
          triangles: twinTris,
          piecesTotal: math.max(1, (outer.piecesTotal / 2).round()),
          center: outer.center,
          radius: outer.radius * 0.94,
          minY: outer.minY,
          maxY: outer.maxY,
          layer: 1,
          blockerId: outer.id,
        )..active = false;
        surfaces.add(twin);
        nextId++;
      }
    }

    // Every color must be a multiple of three so its column can always clear.
    final byColor = <int, List<WoolSurface>>{};
    for (final s in surfaces) {
      byColor.putIfAbsent(s.colorId, () => []).add(s);
    }
    for (final group in byColor.values) {
      final sum = group.fold<int>(0, (a, s) => a + s.piecesTotal);
      final remainder = sum % 3;
      if (remainder == 0) continue;
      final biggest = group.reduce(
        (a, b) => a.piecesTotal >= b.piecesTotal ? a : b,
      );
      biggest.piecesTotal += 3 - remainder;
      biggest.piecesLeft += 3 - remainder;
    }

    var totalPieces = 0;
    for (final s in surfaces) {
      totalPieces += s.piecesTotal;
    }

    var radius = 0.0;
    for (var v = 0; v < geometry.vertexCount; v++) {
      radius = math.max(radius, (_vertex(geometry, v) - meshCenter).length);
    }

    return WoolLevel(
      number: number,
      shapeName: spec.shapeName,
      positions: Float32List.fromList(pos),
      normals: Float32List.fromList(nrm),
      surfaceOfTriangle: Int32List.fromList(triSurface),
      surfaces: surfaces,
      center: meshCenter,
      radius: radius,
      totalPieces: totalPieces,
      colorCount: colors.length,
    );
  }

  static Vec3 _vertex(MeshGeometry g, int i) =>
      Vec3(g.positions[i * 3], g.positions[i * 3 + 1], g.positions[i * 3 + 2]);

  /// Hue in degrees for a packed ARGB color.
  static double _hue(int argb) {
    final r = ((argb >> 16) & 0xFF) / 255.0;
    final g = ((argb >> 8) & 0xFF) / 255.0;
    final b = (argb & 0xFF) / 255.0;
    final max = math.max(r, math.max(g, b));
    final min = math.min(r, math.min(g, b));
    final d = max - min;
    if (d == 0) return 0;
    final double h;
    if (max == r) {
      h = ((g - b) / d) % 6;
    } else if (max == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    return (h * 60 + 360) % 360;
  }

  /// HSV saturation, used to skip near neutral colors in the hue wheel.
  static double _saturation(int argb) {
    final r = ((argb >> 16) & 0xFF) / 255.0;
    final g = ((argb >> 8) & 0xFF) / 255.0;
    final b = (argb & 0xFF) / 255.0;
    final max = math.max(r, math.max(g, b));
    if (max == 0) return 0;
    return (max - math.min(r, math.min(g, b))) / max;
  }

  static Vec3 _meshCenter(MeshGeometry g) {
    var min = Vec3(1e9, 1e9, 1e9);
    var max = Vec3(-1e9, -1e9, -1e9);
    for (var i = 0; i < g.vertexCount; i++) {
      final v = _vertex(g, i);
      min = Vec3(
        math.min(min.x, v.x),
        math.min(min.y, v.y),
        math.min(min.z, v.z),
      );
      max = Vec3(
        math.max(max.x, v.x),
        math.max(max.y, v.y),
        math.max(max.z, v.z),
      );
    }
    return (min + max) * 0.5;
  }
}
