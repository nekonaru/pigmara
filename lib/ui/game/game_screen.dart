import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../data/app_state.dart';
import '../../data/native_bridge.dart';
import '../../game/balance_config.dart';
import '../../game/game_controller.dart';
import '../../game/level_generator.dart';
import '../../game/palette.dart';
import '../../render/wool_scene.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import 'bonus_level_screen.dart';
import 'game_popups.dart';
import 'stage_theme.dart';
import 'stockroom.dart';
import 'yarn_flight.dart';
import '../widgets/localized_text.dart';

enum PauseAction { resume, restart, quit }

enum FailAction { retry, revive, quit }

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.app,
    required this.levelNumber,
    this.zenMode = false,
    this.dailyPuzzle = false,
  });

  final AppState app;
  final int levelNumber;

  /// Practice mode: no hearts and no rewards.
  final bool zenMode;

  /// The date based puzzle, which pays a bonus once per day.
  final bool dailyPuzzle;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final bool _superMode = widget.app.save.superCharges > 0;
  late final GameController _controller = GameController(
    widget.levelNumber,
    superMode: _superMode,
  );
  final WoolSceneState _scene = WoolSceneState();
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _stageKey = GlobalKey();
  final List<GlobalKey> _cellKeys = [];

  final List<YarnFlight> _flights = [];
  final List<PopBurst> _bursts = [];
  Size _stageSize = Size.zero;
  bool _dialogOpen = false;
  bool _wonShown = false;
  bool _lostShown = false;
  bool _revived = false;
  Timer? _hintTimer;

  int _tutorialStep = 0;
  int? _dragSurfaceId;
  int? _dragColorId;
  Offset? _dragPos;
  int? _hoverCell;
  double _pinchBaseZoom = 1;
  double _yawVelocity = 0;
  double _pitchVelocity = 0;
  bool _pointerDown = false;

  bool get _showTutorial =>
      widget.levelNumber <= 3 &&
      widget.levelNumber > widget.app.save.tutorialDone &&
      _tutorialStep < 90;

  bool get _practice => widget.zenMode || widget.dailyPuzzle;

  @override
  void initState() {
    super.initState();
    final run = widget.app.save.runState;
    if (run != null && !widget.zenMode && !widget.dailyPuzzle) {
      _controller.restoreRun(run);
    }
    _scene.reset(_controller.level);
    _scene.autoRotate = widget.app.save.autoRotate;
    _scene.colorblind = widget.app.save.colorblindMode;
    _ensureCellKeys();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _ticker.dispose();
    _scene.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _ensureCellKeys() {
    while (_cellKeys.length < _controller.cells.length) {
      _cellKeys.add(GlobalKey());
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    final step = dt.clamp(0.0, 0.1);
    if (!_dialogOpen) {
      _scene.needsFrames =
          _showTutorial ||
          _controller.isDanger ||
          _flights.isNotEmpty ||
          _bursts.isNotEmpty;
      _scene.tick(step);
    }
    // Turntable inertia after a swipe, in radians per second.
    if (!_dialogOpen &&
        !_pointerDown &&
        _dragSurfaceId == null &&
        (_yawVelocity.abs() > 0.01 || _pitchVelocity.abs() > 0.01)) {
      _scene.rotateBy(_yawVelocity * step, _pitchVelocity * step);
      final decay = math.pow(0.02, step).toDouble();
      _yawVelocity *= decay;
      _pitchVelocity *= decay;
    }
    if (_flights.isNotEmpty) {
      _flights.removeWhere(
        (f) => _scene.clock - f.startedAt > YarnFlight.duration,
      );
    }
    if (_bursts.isNotEmpty) {
      _bursts.removeWhere(
        (b) => _scene.clock - b.startedAt > PopBurst.duration,
      );
    }
  }

  // ------------------------------------------------------------- actions

  void _playSound(String name) {
    if (widget.app.save.soundOn) NativeBridge.playSound(name);
  }

  void _buzz([Haptic kind = Haptic.selection]) {
    if (!widget.app.save.vibrateOn) return;
    switch (kind) {
      case Haptic.selection:
        HapticFeedback.selectionClick();
      case Haptic.medium:
        HapticFeedback.mediumImpact();
      case Haptic.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  void _applyOutcome(TapOutcome outcome, Offset local) {
    _spawnFlight(local, outcome.cellIndex, outcome.colorId);
    _buzz();
    _playSound('tap');
    widget.app.addQuestProgress('yarn', 1);
    if (outcome.cellCleared) widget.app.addQuestProgress('pops', 1);
    if (outcome.surfaceGone) {
      _scene.markCollected(outcome.surfaceId);
      _playSound('pop');
    }
    if (outcome.cellCleared) {
      _playSound('match');
      _buzz(Haptic.medium);
      _spawnBurst(outcome.cellIndex, outcome.colorId);
    }
    if (outcome.targetCompleted) _playSound('coin');
    _afterCollect(outcome);
    _persistRun();
    if (outcome.won) _onWon();
    setState(() {});
  }

  void _persistRun() {
    if (widget.zenMode || widget.dailyPuzzle) return;
    widget.app.setRunState(_controller.snapshotRun());
  }

  void _undo() {
    if (!_controller.canUndo) return;
    _controller.undo();
    _persistRun();
    setState(() {});
  }

  void _handleTap(Offset local) {
    if (_dialogOpen || _controller.status != GameStatus.playing) return;
    final sid = WoolPicker.pick(
      _controller.level,
      local,
      _stageSize,
      _scene.yaw + _scene.idle,
      _scene.pitch,
      _scene.zoom,
    );
    if (sid == null) return;
    final outcome = _controller.tapSurface(sid);
    if (outcome == null) {
      if (_controller.status == GameStatus.lost) _onLost();
      return;
    }
    _applyOutcome(outcome, local);
  }

  void _afterCollect(TapOutcome outcome) {
    if (widget.levelNumber == 1) {
      if (_tutorialStep == 0 && !outcome.cellCleared) {
        setState(() => _tutorialStep = 1);
      } else if (_tutorialStep == 1 && outcome.cellCleared) {
        setState(() => _tutorialStep = 2);
      }
    } else if (_showTutorial && outcome.cellCleared) {
      _finishTutorial();
    }
  }

  void _finishTutorial() {
    widget.app.markTutorialDone(widget.levelNumber);
    setState(() => _tutorialStep = 99);
  }

  void _spawnFlight(Offset local, int cellIndex, int colorId) {
    final start = _stackPointFromStage(local);
    final end = _cellCenterInStack(cellIndex);
    if (start == null || end == null) return;
    setState(() {
      _flights.add(
        YarnFlight(
          start: start,
          end: end,
          color: woolPalette[colorId % woolPalette.length].color,
          startedAt: _scene.clock,
        ),
      );
    });
  }

  void _spawnBurst(int cellIndex, int colorId) {
    final at = _cellCenterInStack(cellIndex);
    if (at == null) return;
    setState(() {
      _bursts.add(
        PopBurst(
          at: at,
          color: woolPalette[colorId % woolPalette.length].color,
          startedAt: _scene.clock,
        ),
      );
    });
  }

  Offset? _stackPointFromStage(Offset local) {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final stageBox = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || stageBox == null) return null;
    return stackBox.globalToLocal(stageBox.localToGlobal(local));
  }

  Offset? _cellCenterInStack(int cellIndex) {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final cellBox =
        _cellKeys[cellIndex].currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || cellBox == null) return null;
    return stackBox.globalToLocal(
      cellBox.localToGlobal(
        Offset(cellBox.size.width / 2, cellBox.size.height * 0.45),
      ),
    );
  }

  void _handleHold(Offset local) {
    if (_dialogOpen) return;
    final sid = WoolPicker.pick(
      _controller.level,
      local,
      _stageSize,
      _scene.yaw + _scene.idle,
      _scene.pitch,
      _scene.zoom,
    );
    _scene.setHeld(sid);
  }

  // ------------------------------------------------------- drag and pinch

  int? _cellAt(Offset localStage) {
    final stageBox = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (stageBox == null) return null;
    final global = stageBox.localToGlobal(localStage);
    for (var i = 0; i < _cellKeys.length && i < _controller.cells.length; i++) {
      final box = _cellKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.inflate(10).contains(global)) return i;
    }
    return null;
  }

  void _onScaleStart(ScaleStartDetails details) {
    _pointerDown = true;
    _pinchBaseZoom = _scene.zoom;
    _dragSurfaceId = null;
    _dragColorId = null;
    _hoverCell = null;
    if (_dialogOpen || _controller.status != GameStatus.playing) return;
    if (details.pointerCount != 1) return;
    final sid = WoolPicker.pick(
      _controller.level,
      details.localFocalPoint,
      _stageSize,
      _scene.yaw + _scene.idle,
      _scene.pitch,
      _scene.zoom,
    );
    if (sid == null) return;
    setState(() {
      _dragSurfaceId = sid;
      _dragColorId = _controller.level.surfaces[sid].colorId;
      _dragPos = details.localFocalPoint;
    });
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount >= 2) {
      _scene.setZoom(_pinchBaseZoom * details.scale);
      return;
    }
    if (_dragSurfaceId != null) {
      setState(() {
        _dragPos = details.localFocalPoint;
        _hoverCell = _cellAt(details.localFocalPoint);
      });
      return;
    }
    _scene.rotateBy(
      details.focalPointDelta.dx * 0.009,
      details.focalPointDelta.dy * 0.009,
    );
    _yawVelocity = details.focalPointDelta.dx * 0.5;
    _pitchVelocity = details.focalPointDelta.dy * 0.5;
    if (widget.levelNumber == 1 &&
        _tutorialStep == 2 &&
        details.focalPointDelta.distance > 4) {
      _finishTutorial();
    }
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _pointerDown = false;
    final sid = _dragSurfaceId;
    final cell = _hoverCell;
    final pos = _dragPos;
    if (sid == null || pos == null) return;
    TapOutcome? outcome;
    if (cell != null) {
      outcome = _controller.placeSurfaceInCell(sid, cell);
    }
    setState(() {
      _dragSurfaceId = null;
      _dragColorId = null;
      _dragPos = null;
      _hoverCell = null;
    });
    if (outcome != null) _applyOutcome(outcome, pos);
  }

  Future<void> _onWon() async {
    if (_wonShown) return;
    _wonShown = true;
    if (widget.zenMode || widget.dailyPuzzle) {
      _playSound('win');
      _buzz(Haptic.heavy);
      final earned = widget.dailyPuzzle ? widget.app.claimDailyPuzzle() : 0;
      _dialogOpen = true;
      final again = await showGameDialog<bool>(
        context,
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: SoftCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.dailyPuzzle
                        ? Icons.calendar_month_rounded
                        : Icons.spa_rounded,
                    color: PigTheme.mint,
                    size: 46,
                  ),
                  const SizedBox(height: 8),
                  LText(
                    widget.dailyPuzzle ? 'Daily puzzle cleared' : 'Zen cleared',
                    style: titleStyle(size: 24),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  LText(
                    earned > 0
                        ? 'You earned $earned coins.'
                        : widget.dailyPuzzle
                        ? 'Come back tomorrow for a new puzzle.'
                        : 'No hearts, no rewards, just the puzzle.',
                    style: bodyStyle(size: 13),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  ChunkyButton(
                    label: 'AGAIN',
                    color: PigTheme.mint,
                    width: 210,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: LText('Home', style: bodyStyle()),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      if (!mounted) return;
      _dialogOpen = false;
      if (again == true) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => GameScreen(
              app: widget.app,
              levelNumber: widget.levelNumber,
              zenMode: widget.zenMode,
              dailyPuzzle: widget.dailyPuzzle,
            ),
          ),
        );
      } else {
        Navigator.of(context).pop();
      }
      return;
    }
    widget.app.setRunState(null);
    _dialogOpen = true;
    _playSound('win');
    _buzz(Haptic.heavy);
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;

    widget.app.addQuestProgress('stars', _controller.stars);
    widget.app.completeLevel(
      widget.levelNumber,
      _controller.stars,
      _controller.coinReward,
    );
    if (_superMode) widget.app.consumeSuperCharge();
    setState(() {});
    LevelGenerator.prefetch(widget.levelNumber + 1);

    // The win is already saved, so the bonus round cannot lose it.
    var bonusCoins = 0;
    if (widget.levelNumber % 10 == 0) {
      bonusCoins =
          await Navigator.of(context).push<int>(
            MaterialPageRoute<int>(
              builder: (_) => BonusLevelScreen(
                app: widget.app,
                levelNumber: widget.levelNumber,
              ),
            ),
          ) ??
          0;
      if (!mounted) return;
      if (bonusCoins > 0) widget.app.addCoins(bonusCoins);
    }

    final totalCoins = _controller.coinReward + bonusCoins;
    final goNext = await showGameDialog<bool>(
      context,
      WinPopup(
        level: widget.levelNumber,
        stars: _controller.stars,
        coins: totalCoins,
        onNext: () => Navigator.of(context).pop(true),
        onHome: () => Navigator.of(context).pop(false),
      ),
    );
    if (!mounted) return;
    _dialogOpen = false;
    if (goNext == true) {
      if (widget.levelNumber >= 340) {
        Navigator.of(context).pop();
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              GameScreen(app: widget.app, levelNumber: widget.levelNumber + 1),
        ),
      );
    } else if (goNext == false) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onLost() async {
    if (_lostShown) return;
    _lostShown = true;
    _playSound('fail');
    _buzz(Haptic.heavy);
    while (mounted) {
      _dialogOpen = true;
      final action = await showGameDialog<FailAction>(
        context,
        FailPopup(
          canRevive: !_revived,
          onRetry: () => Navigator.of(context).pop(FailAction.retry),
          onRevive: () => Navigator.of(context).pop(FailAction.revive),
          onHome: () => Navigator.of(context).pop(FailAction.quit),
        ),
      );
      _dialogOpen = false;
      if (!mounted) return;
      switch (action) {
        case FailAction.retry:
          if (!_practice) {
            widget.app.loseLevel();
            if (widget.app.save.hearts <= 0) {
              await _showNoHearts();
              if (!mounted || widget.app.save.hearts <= 0) return;
            }
          }
          _restart();
          return;
        case FailAction.revive:
          var claimed = _practice || widget.app.save.removeAds;
          if (!claimed) {
            claimed =
                await showGameDialog<bool>(context, const DemoAdDialog()) ==
                true;
            if (!mounted) return;
          }
          if (!claimed) continue;
          _revived = true;
          _lostShown = false;
          _controller.revive();
          _controller.clearHint();
          _scene.setHint(null);
          _ensureCellKeys();
          _persistRun();
          setState(() {});
          return;
        case FailAction.quit:
        case null:
          if (!_practice) {
            widget.app.loseLevel();
            widget.app.setRunState(null);
          }
          if (mounted) Navigator.of(context).pop();
          return;
      }
    }
  }

  Future<void> _showNoHearts() async {
    _dialogOpen = true;
    await showGameDialog<void>(
      context,
      NoHeartsPopup(
        app: widget.app,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
    _dialogOpen = false;
  }

  void _restart() {
    if (!_practice) widget.app.setRunState(null);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          app: widget.app,
          levelNumber: widget.levelNumber,
          zenMode: widget.zenMode,
          dailyPuzzle: widget.dailyPuzzle,
        ),
      ),
    );
  }

  Future<void> _openPause() async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    final action = await showGameDialog<PauseAction>(
      context,
      ListenableBuilder(
        listenable: widget.app,
        builder: (context, _) => PausePopup(
          app: widget.app,
          onResume: () => Navigator.of(context).pop(PauseAction.resume),
          onRestart: () => Navigator.of(context).pop(PauseAction.restart),
          onQuit: () => Navigator.of(context).pop(PauseAction.quit),
        ),
      ),
    );
    _dialogOpen = false;
    if (!mounted) return;
    switch (action) {
      case PauseAction.restart:
        if (!_practice && _controller.hasMoves) {
          final confirmed = await _confirmLeave(
            title: 'Restart level?',
            message: 'You will lose one heart and start this level over.',
            action: 'RESTART',
          );
          if (!confirmed || !mounted) return;
          widget.app.loseLevel();
        }
        _restart();
      case PauseAction.quit:
        final confirmed = await _confirmLeave(
          title: 'Quit level?',
          message: _controller.hasMoves
              ? 'Your progress will be lost and you will lose one heart.'
              : 'Your progress in this level will be lost.',
          action: 'QUIT',
        );
        if (confirmed && mounted) {
          if (!_practice && _controller.hasMoves) widget.app.loseLevel();
          if (!_practice) widget.app.setRunState(null);
          Navigator.of(context).pop();
        }
      case PauseAction.resume:
      case null:
        break;
    }
  }

  Future<bool> _confirmLeave({
    required String title,
    required String message,
    required String action,
  }) async {
    final result = await showGameDialog<bool>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LText(title, style: titleStyle(size: 20)),
                const SizedBox(height: 4),
                LText(
                  message,
                  style: bodyStyle(size: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                ChunkyButton(
                  label: action,
                  color: PigTheme.coral,
                  width: 210,
                  onTap: () => Navigator.of(context).pop(true),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: LText('Keep playing', style: bodyStyle()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return result == true;
  }

  Future<void> _useBooster(Booster booster) async {
    if (_dialogOpen || _controller.status != GameStatus.playing) return;
    final type = switch (booster) {
      Booster.addColumn => 'addColumn',
      Booster.clearColumn => 'clearColumn',
      Booster.scissors => 'scissors',
    };
    if (widget.app.boosterCount(type) <= 0) {
      await _offerBoosterBuy(type);
      return;
    }
    if (booster == Booster.scissors) {
      final outcomes = _controller.scissors();
      if (outcomes.isEmpty) return;
      _finishBooster(type);
      final origin = Offset(_stageSize.width / 2, _stageSize.height / 2);
      for (final outcome in outcomes) {
        _applyOutcome(outcome, origin);
      }
      if (_controller.status == GameStatus.lost) _onLost();
      return;
    }
    final ok = switch (booster) {
      Booster.addColumn => _controller.addColumn(),
      Booster.clearColumn => _controller.clearColumn(),
      Booster.scissors => false,
    };
    if (!ok) return;
    if (booster == Booster.addColumn) _ensureCellKeys();
    _finishBooster(type);
    _persistRun();
    if (_controller.status == GameStatus.won) {
      _onWon();
    } else if (_controller.status == GameStatus.lost) {
      _onLost();
    }
    setState(() {});
  }

  void _finishBooster(String type) {
    widget.app.consumeBooster(type);
    _playSound('booster');
    _buzz(Haptic.medium);
    widget.app.addQuestProgress('boosters', 1);
    if (_showTutorial && widget.levelNumber > 1) _finishTutorial();
  }

  Future<void> _offerBoosterBuy(String type) async {
    const labels = {
      'addColumn': 'Add Column',
      'clearColumn': 'Clear Column',
      'scissors': 'Scissors',
    };
    final price = Balance.boosterPrices[type]!;
    final buy = await showGameDialog<bool>(
      context,
      Builder(
        builder: (dialogContext) => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: SoftCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LText('Out of ${labels[type]}', style: titleStyle(size: 22)),
                  const SizedBox(height: 6),
                  LText(
                    'Buy one for $price coins?',
                    style: bodyStyle(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ChunkyButton(
                    label: 'BUY',
                    color: PigTheme.mint,
                    width: 220,
                    onTap: () => Navigator.of(dialogContext).pop(true),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: LText('Cancel', style: bodyStyle()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!mounted || buy != true) return;
    if (widget.app.buyBooster(type, price)) {
      _playSound('coin');
      setState(() {});
    }
  }

  void _useHint() {
    if (_dialogOpen) return;
    final id = _controller.hint();
    _scene.setHint(id);
    _playSound('tap');
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      _controller.clearHint();
      _scene.setHint(null);
    });
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final level = _controller.level;
    // Respect the system "reduce motion" setting.
    _scene.autoRotate =
        widget.app.save.autoRotate && !MediaQuery.disableAnimationsOf(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _openPause();
      },
      child: Scaffold(
        backgroundColor: PigTheme.cream,
        body: SafeArea(
          child: Stack(
            key: _stackKey,
            children: [
              Column(
                children: [
                  _buildHud(level.shapeName),
                  Expanded(child: _buildStage()),
                  _buildBottom(),
                ],
              ),
              Positioned.fill(
                child: YarnFlightLayer(
                  flights: _flights,
                  bursts: _bursts,
                  clock: () => _scene.clock,
                  repaint: _scene,
                ),
              ),
              if (_showTutorial) _buildTutorial(),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scene,
                    builder: (context, _) {
                      final t = _scene.clock;
                      if (t > 1.6) return const SizedBox.shrink();
                      final opacity = t < 1.0 ? 1.0 : (1.6 - t) / 0.6;
                      return Center(
                        child: Opacity(
                          opacity: opacity.clamp(0.0, 1.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: PigTheme.cocoa.withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: PigTheme.shadow,
                                  blurRadius: 12,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                LText(
                                  'LEVEL ${widget.levelNumber}',
                                  style: titleStyle(
                                    size: 26,
                                    color: Colors.white,
                                  ),
                                ),
                                LText(
                                  _controller.level.shapeName,
                                  style: bodyStyle(
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHud(String shapeName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Column(
        children: [
          Row(
            children: [
              _RoundIconButton(icon: Icons.pause_rounded, onTap: _openPause),
              const SizedBox(width: 8),
              _RoundIconButton(
                icon: Icons.undo_rounded,
                onTap: _undo,
                enabled: _controller.canUndo,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: PigTheme.cocoa.withValues(alpha: 0.08),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      _LevelTypeDot(type: _controller.spec.levelType),
                      if (_superMode) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [PigTheme.mint, PigTheme.sky],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const LText(
                            'SUPER x2',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                      if (_practice) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: PigTheme.mint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: LText(
                            widget.dailyPuzzle ? 'DAILY' : 'ZEN',
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Expanded(
                        child: LText(
                          'LEVEL ${widget.levelNumber} · $shapeName'
                              .toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle(size: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _CoinPill(coins: widget.app.save.coins),
            ],
          ),
          const SizedBox(height: 10),
          _ProgressBar(progress: _controller.progress),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final entry
                    in (_controller.remainingByColor.entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value))))
                  _ColorChip(
                    colorId: entry.key,
                    count: entry.value,
                    selected: _scene.focusColorId == entry.key,
                    colorblind: widget.app.save.colorblindMode,
                    onTap: () => _scene.setFocusColor(
                      _scene.focusColorId == entry.key ? null : entry.key,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStage() {
    final chosen = widget.app.save.stageTheme;
    final theme = chosen >= 0 && widget.app.isStageThemeUnlocked(chosen)
        ? stageThemeAt(chosen)
        : stageThemeFor(widget.levelNumber);
    return LayoutBuilder(
      builder: (context, constraints) {
        _stageSize = Size(constraints.maxWidth, constraints.maxHeight);
        return Stack(
          key: _stageKey,
          children: [
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.15),
                    radius: 0.9,
                    colors: [
                      Colors.white.withValues(alpha: 0.9),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: RadialGradient(
                      radius: 1.1,
                      colors: [
                        Colors.transparent,
                        PigTheme.cocoa.withValues(alpha: 0.07),
                      ],
                      stops: const [0.65, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.glow.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    for (final dot in [
                      (0.12, 0.18, 10.0, theme.dots[0]),
                      (0.85, 0.12, 7.0, theme.dots[1]),
                      (0.08, 0.72, 8.0, theme.dots[2]),
                      (0.9, 0.62, 11.0, theme.dots[3]),
                      (0.22, 0.92, 6.0, theme.dots[4]),
                      (0.72, 0.9, 9.0, theme.dots[5]),
                    ])
                      Positioned(
                        left: constraints.maxWidth * dot.$1,
                        top: constraints.maxHeight * dot.$2,
                        child: Container(
                          width: dot.$3,
                          height: dot.$3,
                          decoration: BoxDecoration(
                            color: dot.$4.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                key: const Key('wool-stage'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _handleTap(details.localPosition),
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onScaleEnd: _onScaleEnd,
                onLongPressStart: (details) =>
                    _handleHold(details.localPosition),
                onLongPressMoveUpdate: (details) =>
                    _handleHold(details.localPosition),
                onLongPressEnd: (_) => _scene.setHeld(null),
                child: CustomPaint(
                  painter: WoolPainter(_scene),
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                ),
              ),
            ),
            if (_dragPos != null && _dragColorId != null)
              Positioned(
                left: _dragPos!.dx - 16,
                top: _dragPos!.dy - 16,
                child: IgnorePointer(
                  child: YarnBall(
                    color:
                        woolPalette[_dragColorId! % woolPalette.length].color,
                    size: 32,
                  ),
                ),
              ),
            Positioned(
              left: 6,
              top: 0,
              bottom: 0,
              child: Center(
                child: _ZoomSlider(
                  value: _scene.zoom,
                  onChanged: _scene.setZoom,
                ),
              ),
            ),
            if (_controller.hintedSurfaceId != null)
              Positioned(
                right: 10,
                top: 8,
                child: _HintBadge(text: 'Look for a glowing patch'),
              ),
            if (_controller.isDanger)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scene,
                    builder: (context, _) {
                      final pulse = 0.5 + 0.5 * math.sin(_scene.clock * 6);
                      final shake = math.sin(_scene.clock * 40) * 1.2;
                      return Transform.translate(
                        offset: Offset(shake, 0),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: PigTheme.coral.withValues(
                                alpha: 0.20 + 0.35 * pulse,
                              ),
                              width: 3,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            if (_showTutorial)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scene,
                    builder: (context, _) {
                      final bob = 6 * math.sin(_scene.clock * 3.2);
                      final align = switch (_tutorialStep) {
                        1 => const Alignment(0, 0.62),
                        2 => const Alignment(0, 0.05),
                        _ => const Alignment(0, 0.15),
                      };
                      return Align(
                        alignment: align,
                        child: Transform.translate(
                          offset: Offset(0, bob),
                          child: const Icon(
                            Icons.touch_app_rounded,
                            size: 46,
                            color: PigTheme.cocoa,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBottom() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: PigTheme.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: PigTheme.cocoa.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _BoosterButton(
                icon: Icons.lightbulb_rounded,
                color: PigTheme.honey,
                count: null,
                onTap: _useHint,
              ),
              _BoosterButton(
                icon: Icons.view_column_rounded,
                color: PigTheme.sky,
                count: widget.app.boosterCount('addColumn'),
                onTap: () => _useBooster(Booster.addColumn),
              ),
              _BoosterButton(
                icon: Icons.cleaning_services_rounded,
                color: PigTheme.lilac,
                count: widget.app.boosterCount('clearColumn'),
                onTap: () => _useBooster(Booster.clearColumn),
              ),
              _BoosterButton(
                icon: Icons.content_cut_rounded,
                color: PigTheme.coral,
                count: widget.app.boosterCount('scissors'),
                onTap: () => _useBooster(Booster.scissors),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final target in _controller.targets)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _TargetCard(
                    target: target,
                    colorblind: widget.app.save.colorblindMode,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 82,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _controller.cells.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: StockroomCellView(
                        cell: _controller.cells[i],
                        cellKey: _cellKeys[i],
                        highlighted: _hoverCell == i,
                        colorblind: widget.app.save.colorblindMode,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorial() {
    final text = switch ((widget.levelNumber, _tutorialStep)) {
      (1, 0) => 'Tap a wool piece to collect it.',
      (1, 1) => 'Three yarns of one color fill a column and pop!',
      (1, _) => 'Swipe to rotate the sculpture. Hold to peek inside.',
      (2, _) => 'Short on space? Add Column opens another column.',
      _ => 'Plan ahead: a full stockroom ends the level.',
    };
    return Positioned(
      left: 20,
      right: 20,
      top: 86,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: PigTheme.cocoa,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: PigTheme.shadow,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.touch_app_rounded,
                color: PigTheme.honey,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LText(
                  text,
                  style: bodyStyle(size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum Haptic { selection, medium, heavy }

/// A 2D order card with three holes that fill as its color is collected.
class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.target, this.colorblind = false});

  final TaskTarget target;
  final bool colorblind;

  @override
  Widget build(BuildContext context) {
    final color = woolPalette[target.colorId % woolPalette.length].color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 66,
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
      ),
      child: Row(
        children: [
          YarnBall(
            color: color,
            size: 20,
            label: colorblind ? colorLetter(target.colorId) : null,
          ),
          const SizedBox(width: 5),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < TaskTarget.need; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 12,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < target.filled
                          ? color
                          : color.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A 2D yarn color chip. Tapping it focuses that color on the sculpture.
class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.colorId,
    required this.count,
    required this.selected,
    required this.onTap,
    this.colorblind = false,
  });

  final int colorId;
  final int count;
  final bool selected;
  final bool colorblind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = woolPalette[colorId % woolPalette.length].color;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(right: 8),
          width: selected ? 52 : 44,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? PigTheme.cocoa : Colors.white,
              width: selected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: LText(
              '${colorblind ? colorLetter(colorId) : ''}$count',
              style: TextStyle(
                color: inkFor(color),
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: _labelFor(icon),
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: PigTheme.coral,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: PigTheme.coralDark.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  static String _labelFor(IconData icon) {
    if (icon == Icons.pause_rounded) return 'Pause';
    if (icon == Icons.undo_rounded) return 'Undo';
    return 'Button';
  }
}

class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: PigTheme.cocoa.withValues(alpha: 0.08),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: PigTheme.honey,
            size: 22,
          ),
          const SizedBox(width: 4),
          LText('$coins', style: titleStyle(size: 14)),
        ],
      ),
    );
  }
}

class _LevelTypeDot extends StatelessWidget {
  const _LevelTypeDot({required this.type});

  final int type;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      1 => PigTheme.honey,
      2 => PigTheme.coral,
      _ => PigTheme.mint,
    };
    final label = switch (type) {
      1 => 'HARD',
      2 => 'CRAZY',
      _ => 'EASY',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LText(
        label,
        style: const TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 16,
      decoration: BoxDecoration(
        color: PigTheme.cocoa.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress.clamp(0.01, 1.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [PigTheme.mint, PigTheme.sky],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final Color color;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasStock = count == null || count! > 0;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 66,
        height: 58,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: hasStock
                    ? color
                    : PigTheme.cocoa.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                boxShadow: hasStock
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Icon(icon, color: Colors.white, size: 25),
            ),
            if (count != null)
              Positioned(
                right: 2,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: PigTheme.cocoa,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: LText(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZoomSlider extends StatelessWidget {
  const _ZoomSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(22),
      ),
      child: RotatedBox(
        quarterTurns: 3,
        child: SizedBox(
          width: 110,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: PigTheme.coral.withValues(alpha: 0.55),
              inactiveTrackColor: PigTheme.cocoa.withValues(alpha: 0.14),
              thumbColor: PigTheme.coral,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 8,
                elevation: 2,
              ),
            ),
            child: Slider(
              value: value.clamp(0.7, 1.6),
              min: 0.7,
              max: 1.6,
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    );
  }
}

class _HintBadge extends StatelessWidget {
  const _HintBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.9, end: 1.05),
      duration: const Duration(milliseconds: 500),
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: PigTheme.honey,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lightbulb_rounded, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            LText(
              text,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
