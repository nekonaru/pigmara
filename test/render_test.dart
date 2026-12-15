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
    var sumR = 0;
    var sumG = 0;
    var sumB = 0;
    final colors = <int>{};
    for (var i = 0; i < data.lengthInBytes; i += 4) {
      final a = data.getUint8(i + 3);
      if (a < 10) continue;
      painted++;
      final pr = data.getUint8(i);
      final pg = data.getUint8(i + 1);
      final pb = data.getUint8(i + 2);
      sumR += pr;
      sumG += pg;
      sumB += pb;
      colors.add(((pr >> 4) << 8) | ((pg >> 4) << 4) | (pb >> 4));
    }
    final meanBrightness = (sumR + sumG + sumB) / (3 * painted);
    expect(
      meanBrightness,
      greaterThan(90),
      reason: 'the sculpture should stay bright, got $meanBrightness',
    );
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
