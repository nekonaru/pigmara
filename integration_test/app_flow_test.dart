import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pigmara/app.dart';
import 'package:pigmara/data/native_bridge.dart';
import 'package:pigmara/ui/game/stockroom.dart';

/// End to end check that runs the real app on a device:
/// `flutter test integration_test -d <device>`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // Start every run from a fresh save so the test is deterministic.
    final dir = await NativeBridge.saveDirectory() ?? Directory.systemTemp.path;
    final file = File('$dir/pigmara_save.json');
    if (file.existsSync()) file.deleteSync();
    final backup = File('$dir/pigmara_save.json.bak');
    if (backup.existsSync()) backup.deleteSync();
  });

  Future<void> closeStartDialogs(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    if (find.text('START').evaluate().isNotEmpty) {
      await tester.tap(find.text('START'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 1));
    }
    // Claim the daily reward if it opened on top of home.
    if (find.text('CLAIM').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('CLAIM'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('CLAIM'));
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('home, play level 1 and clear it', (tester) async {
    await tester.pumpWidget(const PigmaraApp());
    await closeStartDialogs(tester);

    expect(find.text('PLAY'), findsOneWidget);
    await tester.ensureVisible(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 300));

    // Wait for the level to be generated and the stage to appear.
    final stage = find.byKey(const Key('wool-stage'));
    for (var i = 0; i < 40 && stage.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('LEVEL 1'), findsWidgets);
    expect(stage, findsOneWidget);
    final rect = tester.getRect(stage);

    // Tap a grid of points over the sculpture, rotating it between rounds.
    final offsets = <Offset>[
      for (final fx in [0.30, 0.40, 0.50, 0.60, 0.70])
        for (final fy in [0.25, 0.40, 0.50, 0.60, 0.75])
          Offset(rect.width * fx, rect.height * fy),
    ];
    var won = false;
    for (var round = 0; round < 30 && !won; round++) {
      for (final o in offsets) {
        await tester.tapAt(rect.topLeft + o);
        await tester.pump(const Duration(milliseconds: 40));
        if (find.text('Wool collected!').evaluate().isNotEmpty) {
          won = true;
          break;
        }
      }
      // Rotate the sculpture from an empty corner so the hidden side becomes
      // reachable (dragging from a patch would grab yarn instead).
      await tester.dragFrom(
        Offset(rect.left + 24, rect.top + 20),
        const Offset(-140, 0),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(won, isTrue, reason: 'level 1 should be clearable');
    expect(find.byType(StockroomCellView), findsWidgets);
  });

  testWidgets('every meta screen opens and closes', (tester) async {
    await tester.pumpWidget(const PigmaraApp());
    await closeStartDialogs(tester);

    Future<void> openQuickAction(String label, String expected) async {
      final finder = find.text(label);
      await tester.ensureVisible(finder);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(expected), findsWidgets, reason: label);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(seconds: 1));
    }

    await openQuickAction('Quests', 'Quests');
    await openQuickAction('Race', 'Ocean Race');
    await openQuickAction('Travel', 'Travel Album');
    await openQuickAction('Cards', 'Cards');
    await openQuickAction('Shop', 'Shop');

    // Settings from the top bar.
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Settings'), findsWidgets);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pump(const Duration(seconds: 1));

    // Level browser.
    await tester.tap(find.text('LEVELS'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Levels'), findsWidgets);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await tester.pump(const Duration(seconds: 1));
  });
}
