import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../../game/level_generator.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/mascot.dart';
import 'game_screen.dart';
import '../widgets/localized_text.dart';

/// Shows while a level mesh is generated off the UI isolate.
class LevelLoadingScreen extends StatefulWidget {
  const LevelLoadingScreen({
    super.key,
    required this.app,
    required this.levelNumber,
    this.zenMode = false,
    this.dailyPuzzle = false,
  });

  final AppState app;
  final int levelNumber;
  final bool zenMode;
  final bool dailyPuzzle;

  @override
  State<LevelLoadingScreen> createState() => _LevelLoadingScreenState();
}

class _LevelLoadingScreenState extends State<LevelLoadingScreen> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await Future.wait<void>([
        LevelGenerator.generateAsync(widget.levelNumber),
        Future<void>.delayed(const Duration(milliseconds: 450)),
      ]);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          app: widget.app,
          levelNumber: widget.levelNumber,
          zenMode: widget.zenMode,
          dailyPuzzle: widget.dailyPuzzle,
        ),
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
            LText('LEVEL ${widget.levelNumber}', style: titleStyle(size: 26)),
            const SizedBox(height: 2),
            LText(spec.shapeName, style: bodyStyle(size: 14)),
            const SizedBox(height: 18),
            if (_failed) ...[
              LText('The wool got tangled.', style: bodyStyle(size: 14)),
              const SizedBox(height: 10),
              ChunkyButton(
                label: 'TRY AGAIN',
                color: PigTheme.mint,
                width: 200,
                onTap: () {
                  setState(() => _failed = false);
                  _load();
                },
              ),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: LText('Back', style: bodyStyle()),
              ),
            ] else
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
