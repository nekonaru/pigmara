import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pigmara/app.dart';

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
      await tester.tap(find.text('CLAIM'));
      await tester.pump(const Duration(milliseconds: 400));
    }

    expect(find.text('PLAY'), findsOneWidget);
    await tester.tap(find.text('PLAY'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('LEVEL 1'), findsOneWidget);

    final stage = find.byKey(const Key('wool-stage'));
    expect(stage, findsOneWidget);
    final rect = tester.getRect(stage);

    // Peel the sculpture by tapping a small grid of points over and over.
    final offsets = <Offset>[
      Offset(rect.width * 0.5, rect.height * 0.5),
      Offset(rect.width * 0.45, rect.height * 0.45),
      Offset(rect.width * 0.55, rect.height * 0.5),
      Offset(rect.width * 0.5, rect.height * 0.6),
      Offset(rect.width * 0.42, rect.height * 0.55),
    ];
    var won = false;
    for (var round = 0; round < 40 && !won; round++) {
      for (final o in offsets) {
        await tester.tapAt(rect.topLeft + o);
        await tester.pump(const Duration(milliseconds: 60));
        if (find.text('Wool collected!').evaluate().isNotEmpty) {
          won = true;
          break;
        }
      }
    }
    expect(won, isTrue, reason: 'level 1 should be clearable');
  });
}
