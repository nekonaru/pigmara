import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../data/app_state.dart';
import '../../data/native_bridge.dart';
import '../../game/game_controller.dart';
import '../../game/palette.dart';
import '../../render/wool_scene.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import 'game_popups.dart';
import 'stockroom.dart';
import 'yarn_flight.dart';

enum PauseAction { resume, restart, quit }

enum FailAction { retry, revive, quit }

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.app, required this.levelNumber});

  final AppState app;
  final int levelNumber;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameController _controller = GameController(widget.levelNumber);
  final WoolSceneState _scene = WoolSceneState();
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _stageKey = GlobalKey();
  final List<GlobalKey> _cellKeys = [];

  final List<YarnFlight> _flights = [];
  Size _stageSize = Size.zero;
  bool _dialogOpen = false;
  bool _wonShown = false;
  bool _lostShown = false;
  bool _tutorialVisible = true;
  bool _revived = false;

  @override
  void initState() {
    super.initState();
    _scene.reset(_controller.level);
    _ensureCellKeys();
    _ticker = createTicker(_onTick)..start();
    if (widget.levelNumber > 3) _tutorialVisible = false;
  }

  @override
  void dispose() {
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
    _scene.tick(dt.clamp(0.0, 0.1));
    if (_flights.isNotEmpty) {
      setState(() {
        _flights.removeWhere(
          (f) => _scene.clock - f.startedAt > YarnFlight.duration,
        );
      });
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
    if (_tutorialVisible) setState(() => _tutorialVisible = false);
    final outcome = _controller.tapSurface(sid);
    if (outcome == null) {
      if (_controller.status == GameStatus.lost) _onLost();
      return;
    }
    _spawnFlight(local, outcome.cellIndex, outcome.colorId);
    _buzz();
    _playSound('tap');
    if (outcome.surfaceGone) {
      _scene.markCollected(sid);
      _playSound('pop');
    }
    if (outcome.cellCleared) {
      _playSound('match');
      _buzz(Haptic.medium);
    }
    if (outcome.won) _onWon();
    setState(() {});
  }

  void _spawnFlight(Offset local, int cellIndex, int colorId) {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final stageBox = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    final cellBox =
        _cellKeys[cellIndex].currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || stageBox == null || cellBox == null) return;
    final startGlobal = stageBox.localToGlobal(local);
    final endGlobal = cellBox.localToGlobal(
      Offset(cellBox.size.width / 2, cellBox.size.height * 0.45),
    );
    setState(() {
      _flights.add(
        YarnFlight(
          start: stackBox.globalToLocal(startGlobal),
          end: stackBox.globalToLocal(endGlobal),
          color: woolPalette[colorId % woolPalette.length].color,
          startedAt: _scene.clock,
        ),
      );
    });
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

  Future<void> _onWon() async {
    if (_wonShown) return;
    _wonShown = true;
    _playSound('win');
    _buzz(Haptic.heavy);
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    widget.app.completeLevel(
      widget.levelNumber,
      _controller.stars,
      _controller.coinReward,
    );
    setState(() {});
    _dialogOpen = true;
    final goNext = await showGameDialog<bool>(
      context,
      WinPopup(
        level: widget.levelNumber,
        stars: _controller.stars,
        coins: _controller.coinReward,
        onNext: () => Navigator.of(context).pop(true),
        onHome: () => Navigator.of(context).pop(false),
      ),
    );
    if (!mounted) return;
    _dialogOpen = false;
    if (goNext == true) {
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
        if (!widget.app.spendHeart()) {
          await _showNoHearts();
          return;
        }
        _restart();
      case FailAction.revive:
        if (widget.app.save.removeAds) {
          _revived = true;
          _lostShown = false;
          _controller.revive();
          _ensureCellKeys();
          setState(() {});
          return;
        }
        final claimed = await showGameDialog<bool>(
          context,
          const DemoAdDialog(),
        );
        if (!mounted) return;
        if (claimed == true) {
          _revived = true;
          _lostShown = false;
          _controller.revive();
          _ensureCellKeys();
          setState(() {});
        }
      case FailAction.quit:
      case null:
        if (mounted) Navigator.of(context).pop();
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            GameScreen(app: widget.app, levelNumber: widget.levelNumber),
      ),
    );
  }

  Future<void> _openPause() async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    final action = await showGameDialog<PauseAction>(
      context,
      PausePopup(
        app: widget.app,
        onResume: () => Navigator.of(context).pop(PauseAction.resume),
        onRestart: () => Navigator.of(context).pop(PauseAction.restart),
        onQuit: () => Navigator.of(context).pop(PauseAction.quit),
      ),
    );
    _dialogOpen = false;
    if (!mounted) return;
    switch (action) {
      case PauseAction.restart:
        _restart();
      case PauseAction.quit:
        Navigator.of(context).pop();
      case PauseAction.resume:
      case null:
        break;
    }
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
    if (!widget.app.consumeBooster(type)) return;
    switch (booster) {
      case Booster.addColumn:
        _controller.addColumn();
        _ensureCellKeys();
      case Booster.clearColumn:
        _controller.clearColumn();
      case Booster.scissors:
        _controller.scissors();
    }
    _playSound('booster');
    _buzz(Haptic.medium);
    if (_controller.status == GameStatus.won) _onWon();
    setState(() {});
  }

  Future<void> _offerBoosterBuy(String type) async {
    const prices = {'addColumn': 250, 'clearColumn': 400, 'scissors': 400};
    const labels = {
      'addColumn': 'Add Column',
      'clearColumn': 'Clear Column',
      'scissors': 'Scissors',
    };
    final price = prices[type]!;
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
                  Text('Out of ${labels[type]}', style: titleStyle(size: 22)),
                  const SizedBox(height: 6),
                  Text(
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
                    child: Text('Cancel', style: bodyStyle()),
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
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      _controller.clearHint();
      _scene.setHint(null);
    });
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final level = _controller.level;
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
                child: YarnFlightLayer(flights: _flights, clock: _scene.clock),
              ),
              if (_tutorialVisible && widget.levelNumber <= 3) _buildTutorial(),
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
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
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
        ],
      ),
    );
  }

  Widget _buildStage() {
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
              child: GestureDetector(
                key: const Key('wool-stage'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _handleTap(details.localPosition),
                onPanUpdate: (details) => _scene.rotateBy(
                  details.delta.dx * 0.009,
                  details.delta.dy * 0.009,
                ),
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
            if (_tutorialVisible && widget.levelNumber <= 3)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _scene,
                    builder: (context, _) {
                      final bob = 6 * math.sin(_scene.clock * 3.2);
                      return Align(
                        alignment: const Alignment(0, 0.15),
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
    final text = switch (widget.levelNumber) {
      1 => 'Tap a wool piece to collect it.',
      2 => 'Three yarns of one color fill a column and pop!',
      _ => 'Swipe to rotate. Hold to peek inside.',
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
                child: Text(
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

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
    );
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
          Text('$coins', style: titleStyle(size: 14)),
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
      child: Text(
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
                  child: Text(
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
    return RotatedBox(
      quarterTurns: 3,
      child: SizedBox(
        width: 110,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: PigTheme.cocoa.withValues(alpha: 0.25),
            inactiveTrackColor: PigTheme.cocoa.withValues(alpha: 0.08),
            thumbColor: Colors.white,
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
            Text(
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
