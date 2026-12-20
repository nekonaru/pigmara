import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/app.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/ui/game/game_screen.dart';
import 'package:pigmara/ui/home_screen.dart';
import 'package:pigmara/ui/meta/battle_pass_screen.dart';
import 'package:pigmara/ui/meta/cards_screen.dart';
import 'package:pigmara/ui/meta/level_select_screen.dart';
import 'package:pigmara/ui/meta/ocean_race_screen.dart';
import 'package:pigmara/ui/meta/quests_screen.dart';
import 'package:pigmara/ui/meta/settings_screen.dart';
import 'package:pigmara/ui/meta/shop_screen.dart';
import 'package:pigmara/ui/meta/travel_screen.dart';
import 'package:pigmara/ui/theme.dart';

/// Every screen must fit the smallest supported phone without overflow.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // flutter_test uses the square Ahem font by default, which makes every
    // glyph as wide as the font size. Load the real Roboto from the Flutter
    // SDK so the layout check reflects a real device.
    final exe = File(Platform.resolvedExecutable);
    var dir = exe.parent;
    File? font;
    for (var i = 0; i < 8 && font == null; i++) {
      final candidate = File(
        '${dir.path}/artifacts/material_fonts/roboto-regular.ttf',
      );
      if (candidate.existsSync()) font = candidate;
      dir = dir.parent;
    }
    if (font != null) {
      final data = ByteData.sublistView(font.readAsBytesSync());
      final loader = FontLoader('Roboto')
        ..addFont(Future<ByteData>.value(data));
      await loader.load();
    }
  });
  final screens = <String, Widget Function(AppState)>{
    'home': (app) => const HomeScreen(),
    'levels': (app) => const LevelSelectScreen(),
    'shop': (app) => const ShopScreen(),
    'cards': (app) => const CardsScreen(),
    'travel': (app) => const TravelScreen(),
    'quests': (app) => const QuestsScreen(),
    'race': (app) => const OceanRaceScreen(),
    'battle pass': (app) => const BattlePassScreen(),
    'settings': (app) => const SettingsScreen(),
    'game': (app) => GameScreen(app: app, levelNumber: 1),
  };
  final sizes = <String, Size>{
    'small': const Size(320, 568),
    'phone': const Size(411, 915),
    'tablet': const Size(800, 1280),
  };

  final scales = <String, double>{
    'normal text': 1.0,
    'large text': 1.5,
    'huge text': 2.0,
  };

  for (final entry in screens.entries) {
    for (final sizeEntry in sizes.entries) {
      for (final scaleEntry in scales.entries) {
        // Only sweep the text scales on the common phone size.
        if (scaleEntry.value != 1.0 && sizeEntry.key != 'phone') continue;
        testWidgets(
          '${entry.key} fits ${sizeEntry.key} with ${scaleEntry.key}',
          (tester) async {
            tester.view.physicalSize = sizeEntry.value;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final app = AppState();
            await tester.pumpWidget(
              AppScope(
                app: app,
                child: MaterialApp(
                  theme: PigTheme.theme(),
                  home: Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(scaleEntry.value),
                      ),
                      child: entry.value(app),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 400));
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
