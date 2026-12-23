import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/ui/widgets/countdown_text.dart';
import 'package:pigmara/ui/widgets/pills.dart';

void main() {
  testWidgets('hearts pill shows a live countdown while regenerating', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HeartsPill(
            hearts: 2,
            timerTarget: DateTime.now().add(const Duration(minutes: 5)),
          ),
        ),
      ),
    );
    expect(find.byType(CountdownText), findsOneWidget);
  });

  testWidgets('hearts pill hides the countdown when full', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: HeartsPill(hearts: 5))),
    );
    expect(find.byType(CountdownText), findsNothing);
  });
}
