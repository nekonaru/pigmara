import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../data/app_state.dart';
import '../../data/native_bridge.dart';
import '../../game/balance_config.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/localized_text.dart';

/// Bonus coin rush: catch flying coins, dodge bombs, keep what you catch.
/// Returns the collected coins through Navigator.pop.
class BonusLevelScreen extends StatefulWidget {
  const BonusLevelScreen({
    super.key,
    required this.app,
    required this.levelNumber,
  });

  final AppState app;
  final int levelNumber;

  @override
  State<BonusLevelScreen> createState() => _BonusLevelScreenState();
}

class _Item {
  _Item({
    required this.pos,
    required this.vel,
    required this.isBomb,
    required this.spin,
  });

  Offset pos;
  Offset vel;
  final bool isBomb;
  double spin;
  bool dead = false;
}

class _BonusLevelScreenState extends State<BonusLevelScreen>
    with SingleTickerProviderStateMixin {
  static const double gravity = 620;
  static const double duration = 15;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final List<_Item> _items = [];
  final math.Random _rng = math.Random();
  double _elapsed = 0;
  double _spawnTimer = 0;
  int _coins = 0;
  int _bombs = 0;
  double _flash = 0;
  bool _finished = false;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    if (_finished) return;
    _elapsed += dt;
    _spawnTimer -= dt;
    _flash = math.max(0, _flash - dt * 2.5);

    if (_spawnTimer <= 0) {
      _spawnTimer = math.max(0.18, 0.46 - _elapsed * 0.015);
      final isBomb = _rng.nextDouble() < 0.22;
      final vy = -(620 + _rng.nextDouble() * 220);
      final vx = (_rng.nextDouble() - 0.5) * 380;
      _items.add(
        _Item(
          pos: Offset(_size.width / 2, _size.height - 40),
          vel: Offset(vx, vy),
          isBomb: isBomb,
          spin: _rng.nextDouble() * math.pi,
        ),
      );
    }

    for (final item in _items) {
      item.vel = Offset(item.vel.dx, item.vel.dy + gravity * dt);
      item.pos += item.vel * dt;
      item.spin += dt * 3;
      if (item.pos.dy > _size.height + 60) item.dead = true;
    }
    _items.removeWhere((i) => i.dead);

    if (_elapsed >= duration) {
      _finished = true;
      _showResult();
    }
    setState(() {});
  }

  void _onTap(Offset point) {
    if (_finished) return;
    _Item? best;
    var bestDistance = 44.0;
    for (final item in _items) {
      final d = (item.pos - point).distance;
      if (d < bestDistance) {
        bestDistance = d;
        best = item;
      }
    }
    if (best == null) return;
    best.dead = true;
    final canVibrate = widget.app.save.vibrateOn;
    if (best.isBomb) {
      _bombs++;
      _coins = math.max(0, _coins - Balance.coinRushBombPenalty);
      _flash = 1;
      if (canVibrate) HapticFeedback.heavyImpact();
      if (widget.app.save.soundOn) NativeBridge.playSound('fail');
    } else {
      _coins += Balance.coinRushCoin;
      if (canVibrate) HapticFeedback.selectionClick();
      if (widget.app.save.soundOn) NativeBridge.playSound('coin');
    }
    setState(() {});
  }

  Future<void> _showResult() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    if (widget.app.save.soundOn) NativeBridge.playSound('win');
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: PigTheme.cocoa.withValues(alpha: 0.6),
      builder: (dialogContext) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.celebration_rounded,
                  color: PigTheme.honey,
                  size: 46,
                ),
                const SizedBox(height: 8),
                LText('Coin Rush!', style: titleStyle(size: 24)),
                const SizedBox(height: 4),
                LText('You caught $_coins coins.', style: bodyStyle(size: 14)),
                if (_bombs > 0) ...[
                  const SizedBox(height: 2),
                  LText(
                    'Bombs hit: $_bombs',
                    style: bodyStyle(size: 12, color: PigTheme.coral),
                  ),
                ],
                const SizedBox(height: 16),
                ChunkyButton(
                  label: 'COLLECT',
                  color: PigTheme.mint,
                  width: 220,
                  onTap: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(_coins);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF2B2A55),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              _size = Size(constraints.maxWidth, constraints.maxHeight);
              return Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _onTap(d.localPosition),
                      child: CustomPaint(
                        painter: _BonusPainter(
                          items: _items,
                          elapsed: _elapsed,
                          duration: duration,
                          flash: _flash,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.monetization_on_rounded,
                                color: PigTheme.honey,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              LText(
                                '$_coins',
                                style: titleStyle(
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: LText(
                            '${math.max(0, duration - _elapsed).ceil()}s',
                            style: titleStyle(size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_elapsed < 3)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 90,
                      child: IgnorePointer(
                        child: LText(
                          'Tap the coins, avoid the bombs!',
                          textAlign: TextAlign.center,
                          style: titleStyle(
                            size: 15,
                            color: Colors.white.withValues(
                              alpha: (3 - _elapsed) / 3,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BonusPainter extends CustomPainter {
  _BonusPainter({
    required this.items,
    required this.elapsed,
    required this.duration,
    required this.flash,
  });

  final List<_Item> items;
  final double elapsed;
  final double duration;
  final double flash;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B2A55), Color(0xFF43417F), Color(0xFF6A5BC4)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    final star = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final rng = math.Random(11);
    for (var i = 0; i < 40; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.8;
      canvas.drawCircle(Offset(x, y), 1 + rng.nextDouble() * 1.4, star);
    }

    // Moon
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.16),
      28,
      Paint()..color = const Color(0xFFFFF3C4).withValues(alpha: 0.9),
    );

    // Launcher
    final base = Offset(size.width / 2, size.height - 22);
    canvas.drawOval(
      Rect.fromCenter(center: base, width: 110, height: 26),
      Paint()..color = const Color(0xFF1E1D3E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: base - const Offset(0, 14),
          width: 64,
          height: 30,
        ),
        const Radius.circular(12),
      ),
      Paint()..color = PigTheme.coral,
    );
    canvas.drawCircle(
      base - const Offset(0, 14),
      9,
      Paint()..color = const Color(0xFF1E1D3E),
    );

    for (final item in items) {
      canvas.save();
      canvas.translate(item.pos.dx, item.pos.dy);
      canvas.rotate(item.spin);
      if (item.isBomb) {
        canvas.drawCircle(
          Offset.zero,
          17,
          Paint()..color = const Color(0xFF26253F),
        );
        canvas.drawCircle(
          const Offset(-5, -5),
          5,
          Paint()..color = Colors.white.withValues(alpha: 0.18),
        );
        final fuse = Paint()
          ..color = PigTheme.honey
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          const Rect.fromLTWH(4, -26, 16, 18),
          -0.5,
          2.2,
          false,
          fuse,
        );
        canvas.drawCircle(
          const Offset(13, -25),
          3,
          Paint()..color = PigTheme.coral,
        );
      } else {
        canvas.drawCircle(
          Offset.zero,
          16,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.4, -0.4),
              colors: [Color(0xFFFFE08A), Color(0xFFFFB648), Color(0xFFD98F26)],
            ).createShader(const Rect.fromLTWH(-16, -16, 32, 32)),
        );
        canvas.drawCircle(
          Offset.zero,
          16,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFFB87A1E),
        );
        final text = TextPainter(
          text: const TextSpan(
            text: '\$',
            style: TextStyle(
              color: Color(0xFFB87A1E),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
      }
      canvas.restore();
    }

    if (flash > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = PigTheme.coral.withValues(alpha: flash * 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BonusPainter oldDelegate) => true;
}
