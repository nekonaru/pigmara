import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/ui/meta/gallery_screen.dart';
import 'package:pigmara/ui/theme.dart';

void main() {
  testWidgets('the gallery is empty before the first clear', (tester) async {
    final app = AppState();
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GalleryScreen(app: app),
      ),
    );
    expect(find.text('No sculptures yet'), findsOneWidget);
  });

  testWidgets('the gallery lists cleared levels', (tester) async {
    final app = AppState()..save.starsByLevel = {1: 3, 5: 2};
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GalleryScreen(app: app),
      ),
    );
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Level 5'), findsOneWidget);
  });

  testWidgets('a gallery card opens the 3D viewer', (tester) async {
    final app = AppState()..save.starsByLevel = {1: 3};
    await tester.pumpWidget(
      MaterialApp(
        theme: PigTheme.theme(),
        home: GalleryScreen(app: app),
      ),
    );
    await tester.tap(find.text('Level 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Drag to spin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
