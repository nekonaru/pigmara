import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pigmara/app.dart';
import 'package:pigmara/ui/game/stockroom.dart';

/// End to end check that runs the real app on a device:
/// `flutter test integration_test -d <device>`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home, play level 1 and clear it', (tester) async {
    await tester.pumpWidget(const PigmaraApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // Claim the daily reward if it opened on top of home.
    if (find.text('CLAIM').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('CLAIM'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('CLAIM'));
      await tester.pump(const Duration(milliseconds: 500));
    }

    expect(find.text('PLAY'), findsOneWidget);
    await tester.ensureVisible(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('LEVEL 1'), findsOneWidget);

    final stage = find.byKey(const Key('wool-stage'));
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
      await tester.dragFrom(rect.center, const Offset(-140, 0));
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(won, isTrue, reason: 'level 1 should be clearable');
    expect(find.byType(StockroomCellView), findsWidgets);
  });
}
