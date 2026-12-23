import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/math3d.dart';
import '../game/palette.dart';
import '../game/wool_level.dart';

/// Mutable view state for one wool sculpture: rotation, held surface and
/// collection animations. The painter listens to this object directly.
class WoolSceneState extends ChangeNotifier {
  WoolLevel? level;
  double yaw = 0.55;
  double pitch = -0.10;
  double idle = 0;
  double zoom = 1;
  int? heldSurfaceId;
  int? hintSurfaceId;
  int? focusColorId;
  bool autoRotate = true;

  /// Draws a letter on every visible patch, for colorblind players.
  bool colorblind = false;

  /// Set while the host needs continuous frames (for example the tutorial
  /// hint icon) even when nothing else moves.
  bool needsFrames = false;

  /// Surface id to the clock time when it was fully collected.
  final Map<int, double> collectedAt = {};

  /// Monotonic animation clock in seconds, advanced by the host ticker.
  double clock = 0;

  void reset(WoolLevel newLevel) {
    level = newLevel;
    yaw = 0.55;
    pitch = -0.10;
    idle = 0;
    zoom = 1;
    heldSurfaceId = null;
    hintSurfaceId = null;
    collectedAt.clear();
    clock = 0;
    notifyListeners();
  }

  void tick(double dt) {
    final before = idle;
    if (heldSurfaceId == null && autoRotate) {
      idle += dt * 0.12;
    }
    clock += dt;
    if (collectedAt.isNotEmpty) {
      collectedAt.removeWhere((id, at) => clock - at > 1.0);
    }
    // Repaint only when something visible can change.
    if (idle != before ||
        collectedAt.isNotEmpty ||
        hintSurfaceId != null ||
        needsFrames ||
        clock < 1.7) {
      notifyListeners();
    }
  }

  void rotateBy(double dx, double dy) {
    yaw += dx;
    pitch = (pitch - dy).clamp(-0.85, 0.85);
    notifyListeners();
  }

  void setHeld(int? surfaceId) {
    if (heldSurfaceId == surfaceId) return;
    heldSurfaceId = surfaceId;
    notifyListeners();
  }

  void setZoom(double value) {
    zoom = value.clamp(0.7, 1.6);
    notifyListeners();
  }

  void setHint(int? surfaceId) {
    hintSurfaceId = surfaceId;
    notifyListeners();
  }

  void setFocusColor(int? colorId) {
    focusColorId = colorId;
    notifyListeners();
  }

  void markCollected(int surfaceId) {
    collectedAt[surfaceId] = clock;
    notifyListeners();
  }
}

/// Painter for the wool sculpture with smooth per vertex shading.
class WoolPainter extends CustomPainter {
  WoolPainter(this.state) : super(repaint: state);

  final WoolSceneState state;

  static const double _fov = 42 * math.pi / 180;
  static const double cameraFit = 1.06;

  // Scratch buffers reused across frames.
  final List<int> _visible = <int>[];
  final Set<int> _visibleSurfaces = <int>{};
  Int32List _order = Int32List(0);
  Float64List _depth = Float64List(0);
  Float64List _screen = Float64List(0);
  Int32List _colors = Int32List(0);
  Float32List _uvs = Float32List(0);
  Float32List _outline = Float32List(0);

  // Output buffers reused every frame to avoid allocations.
  Float32List _posOut = Float32List(0);
  Int32List _colOut = Int32List(0);
  Float32List _uvOut = Float32List(0);

  static const Color _outlineColor = Color(0xFF3B241B);
  static const bool _drawOutline = true;

  // Long lived paints, so a frame does not allocate them again.
  static final Paint _outlinePaint = Paint()..color = _outlineColor;
  static final Paint _rugPaint = Paint();
  static final Paint _shadowPaint = Paint();

  static ui.Image? _stitchImage;
  static Paint? _stitchPaint;

  /// A seamless tile of knitted V stitches, generated once.
  static void _ensureStitch() {
    if (_stitchImage != null) return;
    const tile = 64;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 64, 64),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFE9E9E9);
    const step = 16.0;
    for (var y = -step; y < tile + step; y += step) {
      for (var x = -step; x < tile + step; x += step) {
        final offset = ((y / step).round()).isEven ? 0.0 : step / 2;
        final path = Path()
          ..moveTo(x + offset, y)
          ..lineTo(x + offset + step / 2, y + step * 0.62)
          ..lineTo(x + offset + step, y);
        canvas.drawPath(path, stitch);
      }
    }
    final picture = recorder.endRecording();
    _stitchImage = picture.toImageSync(tile, tile);
    _stitchPaint = Paint()
      ..shader = ImageShader(
        _stitchImage!,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final level = state.level;
    if (level == null || size.isEmpty) return;

    final w = size.width;
    final h = size.height;
    final f = (h / 2) / math.tan(_fov / 2);
    final radius = math.max(level.radius, 0.2);
    final camDist = radius / math.sin(_fov / 2) * cameraFit / state.zoom;

    final yaw = state.yaw + state.idle;
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(state.pitch);
    final sp = math.sin(state.pitch);
    final cx = level.center.x;
    final cyy = level.center.y;
    final cz = level.center.z;

    final light = const Vec3(-0.35, 0.75, 0.55).normalized;
    final fillLight = const Vec3(0.7, 0.1, 0.5).normalized;

    final pos = level.positions;
    final nrm = level.normals;
    final triCount = level.surfaceOfTriangle.length;
    final surfaces = level.surfaces;

    if (_depth.length < triCount) {
      _depth = Float64List(triCount);
      _screen = Float64List(triCount * 6);
      _colors = Int32List(triCount * 3);
      _uvs = Float32List(triCount * 6);
      _outline = Float32List(triCount * 6);
      _posOut = Float32List(triCount * 6);
      _colOut = Int32List(triCount * 3);
      _uvOut = Float32List(triCount * 6);
    }
    _visible.clear();
    _visibleSurfaces.clear();
    var outlineCount = 0;
    _ensureStitch();

    final clock = state.clock;
    final halfW = w / 2;
    final halfH = h / 2;
    var minX = double.infinity;
    var maxX = -double.infinity;
    var maxY = -double.infinity;

    for (var t = 0; t < triCount; t++) {
      final sid = level.surfaceOfTriangle[t];
      if (sid < 0) continue;
      final surface = surfaces[sid];
      final gone = surface.isGone;
      var shrink = 1.0;
      var alpha = 255;
      if (gone) {
        final at = state.collectedAt[sid];
        if (at == null) continue;
        final age = clock - at;
        if (age > 0.35) continue;
        shrink = 1 - age / 0.35;
        alpha = ((1 - age / 0.35) * 255).clamp(0, 255).toInt();
      }

      // Local positions relative to the sculpture center.
      var p0x = pos[t * 9] - cx,
          p0y = pos[t * 9 + 1] - cyy,
          p0z = pos[t * 9 + 2] - cz;
      var p1x = pos[t * 9 + 3] - cx,
          p1y = pos[t * 9 + 4] - cyy,
          p1z = pos[t * 9 + 5] - cz;
      var p2x = pos[t * 9 + 6] - cx,
          p2y = pos[t * 9 + 7] - cyy,
          p2z = pos[t * 9 + 8] - cz;

      if (shrink != 1) {
        final sc = surface.center;
        final ox = sc.x - cx, oy = sc.y - cyy, oz = sc.z - cz;
        p0x = ox + (p0x - ox) * shrink;
        p0y = oy + (p0y - oy) * shrink;
        p0z = oz + (p0z - oz) * shrink;
        p1x = ox + (p1x - ox) * shrink;
        p1y = oy + (p1y - oy) * shrink;
        p1z = oz + (p1z - oz) * shrink;
        p2x = ox + (p2x - ox) * shrink;
        p2y = oy + (p2y - oy) * shrink;
        p2z = oz + (p2z - oz) * shrink;
      }

      // Rotate positions: Y then X.
      final r0x = cy * p0x + sy * p0z, r0z = -sy * p0x + cy * p0z;
      final r1x = cy * p1x + sy * p1z, r1z = -sy * p1x + cy * p1z;
      final r2x = cy * p2x + sy * p2z, r2z = -sy * p2x + cy * p2z;
      final v0y = cp * p0y - sp * r0z, v0z = sp * p0y + cp * r0z;
      final v1y = cp * p1y - sp * r1z, v1z = sp * p1y + cp * r1z;
      final v2y = cp * p2y - sp * r2z, v2z = sp * p2y + cp * r2z;

      final d0 = camDist - v0z;
      final d1 = camDist - v1z;
      final d2 = camDist - v2z;
      if (d0 < 0.1 || d1 < 0.1 || d2 < 0.1) continue;

      final x0 = halfW + r0x * f / d0, y0 = halfH - v0y * f / d0;
      final x1 = halfW + r1x * f / d1, y1 = halfH - v1y * f / d1;
      final x2 = halfW + r2x * f / d2, y2 = halfH - v2y * f / d2;
      minX = math.min(minX, math.min(x0, math.min(x1, x2)));
      maxX = math.max(maxX, math.max(x0, math.max(x1, x2)));
      maxY = math.max(maxY, math.max(y0, math.max(y1, y2)));

      final area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);
      if (area >= 0) continue;
      if (!gone) _visibleSurfaces.add(sid);

      // A slightly expanded copy forms the outline behind every fill. All
      // outlines are drawn first, so fills cover the interior ones.
      final midX = (x0 + x1 + x2) / 3;
      final midY = (y0 + y1 + y2) / 3;
      for (var k = 0; k < 3; k++) {
        final px = k == 0 ? x0 : (k == 1 ? x1 : x2);
        final py = k == 0 ? y0 : (k == 1 ? y1 : y2);
        final dx = px - midX;
        final dy = py - midY;
        final dist = math.sqrt(dx * dx + dy * dy);
        final grow = 1 + 1.6 / math.max(dist, 1.0);
        _outline[outlineCount * 6 + k * 2] = midX + dx * grow;
        _outline[outlineCount * 6 + k * 2 + 1] = midY + dy * grow;
      }
      outlineCount++;

      // Triplanar stitch coordinates from the local face normal.
      final lfx = (p1y - p0y) * (p2z - p0z) - (p1z - p0z) * (p2y - p0y);
      final lfy = (p1z - p0z) * (p2x - p0x) - (p1x - p0x) * (p2z - p0z);
      final lfz = (p1x - p0x) * (p2y - p0y) - (p1y - p0y) * (p2x - p0x);
      const uvScale = 9.0;
      final ax = lfx.abs(), ay = lfy.abs(), az = lfz.abs();
      if (ay >= ax && ay >= az) {
        _uvs[t * 6] = p0x * uvScale;
        _uvs[t * 6 + 1] = p0z * uvScale;
        _uvs[t * 6 + 2] = p1x * uvScale;
        _uvs[t * 6 + 3] = p1z * uvScale;
        _uvs[t * 6 + 4] = p2x * uvScale;
        _uvs[t * 6 + 5] = p2z * uvScale;
      } else if (ax >= az) {
        _uvs[t * 6] = p0z * uvScale;
        _uvs[t * 6 + 1] = p0y * uvScale;
        _uvs[t * 6 + 2] = p1z * uvScale;
        _uvs[t * 6 + 3] = p1y * uvScale;
        _uvs[t * 6 + 4] = p2z * uvScale;
        _uvs[t * 6 + 5] = p2y * uvScale;
      } else {
        _uvs[t * 6] = p0x * uvScale;
        _uvs[t * 6 + 1] = p0y * uvScale;
        _uvs[t * 6 + 2] = p1x * uvScale;
        _uvs[t * 6 + 3] = p1y * uvScale;
        _uvs[t * 6 + 4] = p2x * uvScale;
        _uvs[t * 6 + 5] = p2y * uvScale;
      }

      final baseColor = paletteArgb(surface.colorId);
      final br = (baseColor >> 16) & 0xFF;
      final bg = (baseColor >> 8) & 0xFF;
      final bb = baseColor & 0xFF;

      final hsh =
          (((p0x * 9.7).floor() * 37 +
                  (p0y * 11.3).floor() * 59 +
                  (p0z * 13.1).floor() * 101) &
              15) /
          15;
      final knit = 0.955 + hsh * 0.06;

      var held = state.heldSurfaceId == sid;
      var hint = state.hintSurfaceId == sid;

      // Bottom-up absorption: collected pieces drain the patch from the
      // bottom, the remaining color stays at the top.
      final progress = surface.piecesTotal > 0
          ? 1 - surface.piecesLeft / surface.piecesTotal
          : 0.0;
      final span = math.max(1e-4, surface.maxY - surface.minY);
      final avgY = (p0y + p1y + p2y) / 3 + cyy;
      final u = ((avgY - surface.minY) / span).clamp(0.0, 1.0);
      var fillFactor = 1.0;
      var edgeGlow = 0.0;
      if (progress > 0 && progress < 1) {
        if (u > progress) {
          fillFactor = 0.45;
        } else if ((u - progress).abs() < 0.07) {
          edgeGlow = 0.35 * (1 - (u - progress).abs() / 0.07);
        }
      }
      final focus = state.focusColorId;
      if (focus != null && surface.colorId != focus) {
        alpha = math.min(alpha, 110);
      }

      for (var k = 0; k < 3; k++) {
        final px = k == 0 ? r0x : (k == 1 ? r1x : r2x);
        final py = k == 0 ? v0y : (k == 1 ? v1y : v2y);
        final pz = k == 0 ? v0z : (k == 1 ? v1z : v2z);

        var nx = nrm[t * 9 + k * 3];
        var ny = nrm[t * 9 + k * 3 + 1];
        var nz = nrm[t * 9 + k * 3 + 2];
        // Rotate the normal: Y then X.
        final nxr = cy * nx + sy * nz;
        final nzr = -sy * nx + cy * nz;
        final nyr = ny;
        final nxf = nxr;
        final nyf = cp * nyr - sp * nzr;
        final nzf = sp * nyr + cp * nzr;

        final ndl = math.max(
          0.0,
          nxf * light.x + nyf * light.y + nzf * light.z,
        );
        final ndlFill = math.max(
          0.0,
          nxf * fillLight.x + nyf * fillLight.y + nzf * fillLight.z,
        );
        final vdx = -px, vdy = -py, vdz = camDist - pz;
        final vl = math.sqrt(vdx * vdx + vdy * vdy + vdz * vdz);
        final vx = vdx / math.max(vl, 1e-6);
        final vy = vdy / math.max(vl, 1e-6);
        final vz = vdz / math.max(vl, 1e-6);
        final facing = (nxf * vx + nyf * vy + nzf * vz).abs();
        final rim = (1 - facing) * (1 - facing) * (1 - facing) * 0.30;

        final hx = light.x + vx;
        final hy = light.y + vy;
        final hz = light.z + vz;
        final hl = math.sqrt(hx * hx + hy * hy + hz * hz);
        final ndh = math.max(
          0.0,
          (nxf * hx + nyf * hy + nzf * hz) / math.max(hl, 1e-6),
        );
        final ndh2 = ndh * ndh;
        final spec = ndh2 * ndh2 * ndh2 * ndh2 * 0.5;

        final ao = 0.80 + 0.20 * (nyf * 0.5 + 0.5);
        final shade = (0.40 + 0.55 * ndl + 0.22 * ndlFill) * knit * ao;

        var r = br * shade + 255 * (spec + rim);
        var g = bg * shade + 255 * (spec + rim);
        var b = bb * shade + 255 * (spec + rim);

        if (!surface.active) {
          r *= 0.55;
          g *= 0.55;
          b *= 0.55;
        }
        if (hint) {
          final pulse = 0.5 + 0.5 * math.sin(clock * 7);
          r += (255 - r) * 0.55 * pulse;
          g += (255 - g) * 0.55 * pulse;
          b += (255 - b) * 0.55 * pulse;
        }
        r = r * fillFactor + 255 * edgeGlow;
        g = g * fillFactor + 255 * edgeGlow;
        b = b * fillFactor + 255 * edgeGlow;

        final ri = r.clamp(0, 255).toInt();
        final gi = g.clamp(0, 255).toInt();
        final bi = b.clamp(0, 255).toInt();
        _colors[t * 3 + k] = (alpha << 24) | (ri << 16) | (gi << 8) | bi;
      }

      if (held) {
        for (var k = 0; k < 3; k++) {
          _colors[t * 3 + k] = (_colors[t * 3 + k] & 0x00FFFFFF) | (80 << 24);
        }
      }

      _depth[t] = (d0 + d1 + d2) / 3;
      _screen[t * 6] = x0;
      _screen[t * 6 + 1] = y0;
      _screen[t * 6 + 2] = x1;
      _screen[t * 6 + 3] = y1;
      _screen[t * 6 + 4] = x2;
      _screen[t * 6 + 5] = y2;
      _visible.add(t);
    }

    final visible = _visible.length;
    if (visible < 2) return;

    if (_order.length < visible) _order = Int32List(visible);
    sortTrianglesFarToNear(_visible, _depth, _order);

    if (_drawOutline && outlineCount > 0) {
      final outlineVertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        Float32List.sublistView(_outline, 0, outlineCount * 6),
      );
      canvas.drawVertices(outlineVertices, BlendMode.srcOver, _outlinePaint);
      outlineVertices.dispose();
    }

    final positions = Float32List.sublistView(_posOut, 0, visible * 6);
    final colors = Int32List.sublistView(_colOut, 0, visible * 3);
    final uvs = Float32List.sublistView(_uvOut, 0, visible * 6);
    for (var i = 0; i < visible; i++) {
      final t = _order[i];
      // Tiny expansion hides rasterization cracks between neighbors.
      final midX =
          (_screen[t * 6] + _screen[t * 6 + 2] + _screen[t * 6 + 4]) / 3;
      final midY =
          (_screen[t * 6 + 1] + _screen[t * 6 + 3] + _screen[t * 6 + 5]) / 3;
      for (var k = 0; k < 3; k++) {
        final px = _screen[t * 6 + k * 2];
        final py = _screen[t * 6 + k * 2 + 1];
        final dx = px - midX;
        final dy = py - midY;
        final dist = math.sqrt(dx * dx + dy * dy);
        final grow = 1 + 0.35 / math.max(dist, 1.0);
        positions[i * 6 + k * 2] = midX + dx * grow;
        positions[i * 6 + k * 2 + 1] = midY + dy * grow;
      }
      colors[i * 3] = _colors[t * 3];
      colors[i * 3 + 1] = _colors[t * 3 + 1];
      colors[i * 3 + 2] = _colors[t * 3 + 2];
      uvs[i * 6] = _uvs[t * 6];
      uvs[i * 6 + 1] = _uvs[t * 6 + 1];
      uvs[i * 6 + 2] = _uvs[t * 6 + 2];
      uvs[i * 6 + 3] = _uvs[t * 6 + 3];
      uvs[i * 6 + 4] = _uvs[t * 6 + 4];
      uvs[i * 6 + 5] = _uvs[t * 6 + 5];
    }

    // Soft rug plus contact shadow under the sculpture.
    if (maxX > minX && maxY > -1e9) {
      final span = maxX - minX;
      final midX = (minX + maxX) / 2;
      final rug = Rect.fromCenter(
        center: Offset(midX, maxY + span * 0.03),
        width: span * 1.35,
        height: math.max(26.0, span * 0.38),
      );
      _rugPaint.shader = ui.Gradient.radial(
        rug.center,
        rug.width / 2,
        const [Color(0x1F43291F), Color(0x0043291F)],
        const [0.45, 1.0],
      );
      canvas.drawOval(rug, _rugPaint);
      final rect = Rect.fromCenter(
        center: Offset(midX, maxY),
        width: span * 0.85,
        height: math.max(18.0, span * 0.12),
      );
      _shadowPaint.shader = ui.Gradient.radial(
        rect.center,
        rect.width / 2,
        const [Color(0x3043291F), Color(0x0043291F)],
      );
      canvas.drawOval(rect, _shadowPaint);
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: uvs,
      colors: colors,
    );
    canvas.drawVertices(vertices, BlendMode.modulate, _stitchPaint!);
    vertices.dispose();

    if (state.colorblind) {
      for (final sid in _visibleSurfaces) {
        final surface = surfaces[sid];
        if (!surface.active || surface.isGone) continue;
        final sc = surface.center;
        final lx = sc.x - cx, ly = sc.y - cyy, lz = sc.z - cz;
        final rx = cy * lx + sy * lz;
        final rz = -sy * lx + cy * lz;
        final vy = cp * ly - sp * rz;
        final vz = sp * ly + cp * rz;
        final d = camDist - vz;
        if (d < 0.1) continue;
        final sx = halfW + rx * f / d;
        final sy2 = halfH - vy * f / d;
        if (sx < 0 || sx > w || sy2 < 0 || sy2 > h) continue;
        final tp = TextPainter(
          text: TextSpan(
            text: colorLetter(surface.colorId),
            style: TextStyle(
              color: inkFor(
                woolPalette[surface.colorId % woolPalette.length].color,
              ),
              fontSize: (f / d * 0.6).clamp(9.0, 20.0),
              fontWeight: FontWeight.w900,
              shadows: const [Shadow(color: Color(0x66000000), blurRadius: 2)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(sx - tp.width / 2, sy2 - tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant WoolPainter oldDelegate) => true;
}

/// Scratch for [sortTrianglesFarToNear], the painter runs on one thread.
final Int32List _depthCounts = Int32List(_depthBuckets + 1);
final Int32List _depthCursor = Int32List(_depthBuckets);
const int _depthBuckets = 256;

/// Orders triangle indices from the farthest to the nearest depth with a
/// counting sort. Triangles inside one bucket keep no particular order.
void sortTrianglesFarToNear(
  List<int> visible,
  Float64List depth,
  Int32List out,
) {
  final count = visible.length;
  if (count == 0) return;
  if (count == 1) {
    out[0] = visible[0];
    return;
  }
  var minD = double.infinity;
  var maxD = -double.infinity;
  for (var i = 0; i < count; i++) {
    final d = depth[visible[i]];
    if (d < minD) minD = d;
    if (d > maxD) maxD = d;
  }
  final span = maxD - minD;
  final scale = span <= 0 ? 0.0 : _depthBuckets / span;
  for (var i = 0; i <= _depthBuckets; i++) {
    _depthCounts[i] = 0;
  }
  for (var i = 0; i < count; i++) {
    final b = ((depth[visible[i]] - minD) * scale).floor().clamp(
      0,
      _depthBuckets - 1,
    );
    _depthCounts[b + 1]++;
  }
  for (var i = 0; i < _depthBuckets; i++) {
    _depthCounts[i + 1] += _depthCounts[i];
    _depthCursor[i] = _depthCounts[i];
  }
  for (var i = 0; i < count; i++) {
    final t = visible[i];
    final b = ((depth[t] - minD) * scale).floor().clamp(0, _depthBuckets - 1);
    out[_depthCursor[b]++] = t;
  }
  // Bucket 0 holds the nearest triangles, so flip for back to front.
  for (var i = 0; i < count ~/ 2; i++) {
    final tmp = out[i];
    out[i] = out[count - 1 - i];
    out[count - 1 - i] = tmp;
  }
}

/// Ray casting against the sculpture triangles.
class WoolPicker {
  static int? pick(
    WoolLevel level,
    Offset point,
    Size size,
    double yaw,
    double pitch,
    double zoom,
  ) {
    final exact = _pickExact(level, point, size, yaw, pitch, zoom);
    if (exact != null) return exact;
    // Forgiving tap: probe a small ring around the finger, nearest ring first.
    for (final radius in const [7.0, 14.0, 22.0]) {
      for (var i = 0; i < 8; i++) {
        final angle = i * math.pi / 4;
        final probe =
            point + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
        final hit = _pickExact(level, probe, size, yaw, pitch, zoom);
        if (hit != null) return hit;
      }
    }
    return null;
  }

  static int? _pickExact(
    WoolLevel level,
    Offset point,
    Size size,
    double yaw,
    double pitch,
    double zoom,
  ) {
    final w = size.width;
    final h = size.height;
    if (w == 0 || h == 0) return null;
    const fov = WoolPainter._fov;
    final f = (h / 2) / math.tan(fov / 2);
    final camDist =
        math.max(level.radius, 0.2) /
        math.sin(fov / 2) *
        WoolPainter.cameraFit /
        zoom;

    final dx = (point.dx - w / 2) / f;
    final dy = -(point.dy - h / 2) / f;
    var dir = Vec3(dx, dy, -1).normalized;
    var origin = Vec3(0, 0, camDist);

    dir = dir.rotateX(-pitch).rotateY(-yaw);
    origin = origin.rotateX(-pitch).rotateY(-yaw) + level.center;

    final pos = level.positions;
    final triCount = level.surfaceOfTriangle.length;
    final surfaces = level.surfaces;
    var bestT = double.infinity;
    int? bestSurface;
    final ox = origin.x, oy = origin.y, oz = origin.z;
    final rdx = dir.x, rdy = dir.y, rdz = dir.z;

    // Reject surfaces whose bounding sphere the ray misses. The sphere holds
    // every vertex, so this never changes which triangle wins.
    final bounds = _boundsFor(level);
    final couldHit = List<bool>.filled(surfaces.length, false);
    for (var i = 0; i < surfaces.length; i++) {
      final s = surfaces[i];
      if (!s.active || s.isGone) continue;
      final r = bounds[i] + 1e-4;
      final sx = ox - s.center.x, sy = oy - s.center.y, sz = oz - s.center.z;
      final b = sx * rdx + sy * rdy + sz * rdz;
      final c = sx * sx + sy * sy + sz * sz - r * r;
      if (c > 0 && b > 0) continue;
      if (b * b - c < 0) continue;
      couldHit[i] = true;
    }

    // Inlined Moller-Trumbore, no allocations per triangle.
    for (var t = 0; t < triCount; t++) {
      final sid = level.surfaceOfTriangle[t];
      if (sid < 0 || !couldHit[sid]) continue;
      final surface = surfaces[sid];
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
      // Keep only front facing triangles, matching what the painter draws.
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

  /// Longest vertex distance from each surface center, computed once per
  /// level and cached weakly.
  static final Expando<Float64List> _surfaceBounds = Expando<Float64List>();

  static Float64List _boundsFor(WoolLevel level) {
    final cached = _surfaceBounds[level];
    if (cached != null) return cached;
    final out = Float64List(level.surfaces.length);
    final pos = level.positions;
    for (var t = 0; t < level.surfaceOfTriangle.length; t++) {
      final sid = level.surfaceOfTriangle[t];
      if (sid < 0) continue;
      final s = level.surfaces[sid];
      for (var v = 0; v < 3; v++) {
        final dx = pos[t * 9 + v * 3] - s.center.x;
        final dy = pos[t * 9 + v * 3 + 1] - s.center.y;
        final dz = pos[t * 9 + v * 3 + 2] - s.center.z;
        final d = math.sqrt(dx * dx + dy * dy + dz * dz);
        if (d > out[sid]) out[sid] = d;
      }
    }
    _surfaceBounds[level] = out;
    return out;
  }
}
