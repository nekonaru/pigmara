import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/game/level_generator.dart';
import 'package:pigmara/render/wool_scene.dart';

void main() {
  test('depth sort is a permutation ordered far to near', () {
    final rng = math.Random(7);
    const n = 500;
    final visible = List<int>.generate(n, (i) => i);
    final depth = Float64List.fromList([
      for (var i = 0; i < n; i++) rng.nextDouble() * 10,
    ]);
    final out = Int32List(n);
    sortTrianglesFarToNear(visible, depth, out);
    expect(out.toSet(), visible.toSet());
    final span = depth.reduce(math.max) - depth.reduce(math.min);
    final bucket = span / 256 + 1e-9;
    for (var i = 1; i < n; i++) {
      expect(depth[out[i]], lessThanOrEqualTo(depth[out[i - 1]] + bucket));
    }
  });

  test('tick keeps the intro and tutorial animating without auto rotate', () {
    final scene = WoolSceneState()..autoRotate = false;
    var notified = 0;
    scene.addListener(() => notified++);

    // The level intro banner fades using the clock, so the first frames
    // must repaint even when the sculpture is not rotating.
    scene.tick(0.1);
    expect(notified, 1);

    scene.tick(2.0);
    expect(notified, 1, reason: 'nothing moves once the intro is over');

    // The tutorial hint icon bobs with the clock.
    scene.needsFrames = true;
    scene.tick(0.016);
    expect(notified, 2);
  });

  testWidgets('colorblind letters paint over the sculpture', (tester) async {
    final level = LevelGenerator.generate(1);
    final scene = WoolSceneState()
      ..reset(level)
      ..colorblind = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: CustomPaint(painter: WoolPainter(scene)),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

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
