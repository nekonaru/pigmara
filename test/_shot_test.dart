import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/app.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/game/level_generator.dart';
import 'package:pigmara/render/wool_scene.dart';
import 'package:pigmara/ui/theme.dart';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        Future<ByteData>.value(
          ByteData.sublistView(File(file).readAsBytesSync()),
        ),
      );
    }
    await loader.load();
  }

  await load('Fredoka', [
    'assets/fonts/Fredoka-SemiBold.ttf',
    'assets/fonts/Fredoka-Bold.ttf',
  ]);
  await load('Nunito', [
    'assets/fonts/Nunito-Regular.ttf',
    'assets/fonts/Nunito-SemiBold.ttf',
    'assets/fonts/Nunito-Bold.ttf',
    'assets/fonts/Nunito-ExtraBold.ttf',
  ]);
}

Future<void> _shot(
  WidgetTester tester,
  String name,
  Widget child, {
  double pixelRatio = 1,
}) async {
  tester.view.physicalSize = const Size(411, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = AppState()..save.hasOnboarded = true;
  final key = GlobalKey();
  await tester.pumpWidget(
    AppScope(
      app: app,
      child: MaterialApp(
        theme: PigTheme.theme(),
        home: RepaintBoundary(key: key, child: child),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1800));
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  File('build/shots/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('closeup', (tester) async {
    final level = LevelGenerator.generate(8);
    final scene = WoolSceneState()
      ..reset(level)
      ..zoom = 1.6;
    await _shot(
      tester,
      'closeup',
      Center(
        child: SizedBox(
          width: 400,
          height: 400,
          child: CustomPaint(painter: WoolPainter(scene)),
        ),
      ),
      pixelRatio: 2,
    );
  });
}
