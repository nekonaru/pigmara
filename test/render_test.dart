import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/level_generator.dart';
import 'package:pigmara/render/wool_scene.dart';

void main() {
  testWidgets('wool painter draws a colorful, visible sculpture', (
    tester,
  ) async {
    final level = LevelGenerator.generate(1);
    final scene = WoolSceneState()..reset(level);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 400,
                height: 400,
                child: CustomPaint(painter: WoolPainter(scene)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      return image.toByteData(format: ui.ImageByteFormat.rawRgba);
    });

    final data = bytes!;
    var painted = 0;
    final colors = <int>{};
    for (var i = 0; i < data.lengthInBytes; i += 4) {
      final a = data.getUint8(i + 3);
      if (a < 10) continue;
      painted++;
      final r = data.getUint8(i) >> 4;
      final g = data.getUint8(i + 1) >> 4;
      final b = data.getUint8(i + 2) >> 4;
      colors.add((r << 8) | (g << 4) | b);
    }
    final ratio = painted / (400 * 400);
    expect(
      ratio,
      inInclusiveRange(0.05, 0.8),
      reason: 'sculpture should cover part of the canvas, got $ratio',
    );
    expect(
      colors.length,
      greaterThan(12),
      reason: 'shading should produce many tones, got ${colors.length}',
    );
  });
}
