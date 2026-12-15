import 'dart:typed_data';

import '../core/math3d.dart';

/// One contiguous patch of wool on a sculpture, in a single color.
class WoolSurface {
  WoolSurface({
    required this.id,
    required this.colorId,
    required this.triangles,
    required this.piecesTotal,
    required this.center,
    required this.radius,
    required this.minY,
    required this.maxY,
    this.layer = 0,
    this.blockerId = -1,
  }) : piecesLeft = piecesTotal;

  final int id;
  final int colorId;
  final List<int> triangles;
  final int piecesTotal;
  int piecesLeft;
  final Vec3 center;
  final double radius;

  /// Vertical extent in sculpture space, used for the bottom-up fill look.
  final double minY;
  final double maxY;
  final int layer;
  final int blockerId;

  bool get isGone => piecesLeft <= 0;

  /// Set by the game controller: false while a blocker surface still exists.
  bool active = true;

  double get fractionLeft => piecesTotal == 0 ? 0 : piecesLeft / piecesTotal;
}

/// A complete wool sculpture with its surfaces and triangle level data.
class WoolLevel {
  WoolLevel({
    required this.number,
    required this.shapeName,
    required this.positions,
    required this.normals,
    required this.surfaceOfTriangle,
    required this.surfaces,
    required this.center,
    required this.radius,
    required this.totalPieces,
    required this.colorCount,
  });

  final int number;
  final String shapeName;

  /// 9 floats per triangle in local space.
  final Float32List positions;

  /// 9 floats per triangle, one normal per vertex.
  final Float32List normals;

  /// Surface id per triangle.
  final Int32List surfaceOfTriangle;

  final List<WoolSurface> surfaces;
  final Vec3 center;
  final double radius;
  final int totalPieces;
  final int colorCount;

  int get triangleCount => surfaceOfTriangle.length;
}
