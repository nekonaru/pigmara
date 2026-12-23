import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/app.dart';
import 'package:pigmara/core/l10n.dart';
import 'package:pigmara/data/app_state.dart';
import 'package:pigmara/ui/meta/settings_screen.dart';
import 'package:pigmara/ui/theme.dart';

void main() {
  testWidgets('switching language in settings translates the ui', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState();
    addTearDown(() => setUiLanguage('en'));
    await tester.pumpWidget(
      LanguageScope(
        notifier: uiLanguage,
        child: AppScope(
          app: app,
          child: MaterialApp(
            theme: PigTheme.theme(),
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Preferences'), findsOneWidget);

    await tester.tap(find.text('Language').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bahasa Indonesia').last);
    await tester.pumpAndSettle();

    expect(app.save.language, 'id');
    expect(find.text('Preferensi'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Preferences'), findsNothing);
  });
}
