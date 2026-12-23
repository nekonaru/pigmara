import 'package:flutter/material.dart';

import 'core/l10n.dart';
import 'data/app_state.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';
import 'ui/widgets/mascot.dart';

/// Provides the single [AppState] instance to the whole widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState app, required super.child})
    : super(notifier: app);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.notifier!;
  }

  static AppState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
}

class PigmaraApp extends StatefulWidget {
  const PigmaraApp({super.key});

  @override
  State<PigmaraApp> createState() => _PigmaraAppState();
}

class _PigmaraAppState extends State<PigmaraApp> {
  late final AppState _app = AppState();

  @override
  void initState() {
    super.initState();
    _app.load();
  }

  @override
  void dispose() {
    _app.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      notifier: uiLanguage,
      child: AppScope(
        app: _app,
        child: MaterialApp(
          title: 'Pigmara',
          debugShowCheckedModeBanner: false,
          theme: PigTheme.theme(),
          home: AnimatedBuilder(
            animation: _app,
            builder: (context, _) {
              if (!_app.loaded) return const _SplashScreen();
              return const HomeScreen();
            },
          ),
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ChameleonMascot(size: 180),
            const SizedBox(height: 8),
            Text('Pigmara', style: titleStyle(size: 40)),
            const SizedBox(height: 6),
            Text('Sort the yarn, free the wool', style: bodyStyle(size: 14)),
            const SizedBox(height: 24),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: PigTheme.coral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
