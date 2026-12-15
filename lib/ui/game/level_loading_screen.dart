import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../../game/level_generator.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import 'game_screen.dart';

/// Shows while a level mesh is generated off the UI isolate.
class LevelLoadingScreen extends StatefulWidget {
  const LevelLoadingScreen({
    super.key,
    required this.app,
    required this.levelNumber,
  });

  final AppState app;
  final int levelNumber;

  @override
  State<LevelLoadingScreen> createState() => _LevelLoadingScreenState();
}

class _LevelLoadingScreenState extends State<LevelLoadingScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.wait<void>([
      LevelGenerator.generateAsync(widget.levelNumber),
      Future<void>.delayed(const Duration(milliseconds: 450)),
    ]);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            GameScreen(app: widget.app, levelNumber: widget.levelNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = specForLevel(widget.levelNumber);
    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ChameleonMascot(size: 150),
            const SizedBox(height: 10),
            Text('LEVEL ${widget.levelNumber}', style: titleStyle(size: 26)),
            const SizedBox(height: 2),
            Text(spec.shapeName, style: bodyStyle(size: 14)),
            const SizedBox(height: 18),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                color: PigTheme.coral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
