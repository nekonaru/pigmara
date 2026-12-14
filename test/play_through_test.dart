import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/ui/game/game_screen.dart';
import 'package:pigmara/ui/theme.dart';

void main() {
  testWidgets('level 1 can be cleared by tapping and rotating', (tester) async {
    tester.view.physicalSize = const Size(1264, 681);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GameScreen(app: app, levelNumber: 1),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final stage = find.byKey(const Key('wool-stage'));
    final rect = tester.getRect(stage);

    final offsets = <Offset>[
      for (final fx in [0.30, 0.40, 0.50, 0.60, 0.70])
        for (final fy in [0.25, 0.40, 0.50, 0.60, 0.75])
          Offset(rect.width * fx, rect.height * fy),
    ];

    var won = false;
    for (var round = 0; round < 30 && !won; round++) {
      for (final o in offsets) {
        await tester.tapAt(rect.topLeft + o);
        await tester.pump(const Duration(milliseconds: 60));
        if (find.text('Wool collected!').evaluate().isNotEmpty) {
          won = true;
          break;
        }
      }
      // Rotate the sculpture so the hidden side becomes reachable.
      await tester.dragFrom(rect.center, const Offset(-140, 0));
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(won, isTrue, reason: 'level 1 should be clearable');
  });
}
