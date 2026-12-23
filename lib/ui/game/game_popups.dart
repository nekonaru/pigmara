import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/countdown_text.dart';
import '../widgets/mascot.dart';
import '../widgets/staggered.dart';
import '../widgets/localized_text.dart';

Future<T?> showGameDialog<T>(BuildContext context, Widget child) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'dialog',
    barrierColor: PigTheme.cocoa.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) => PopScope(
      canPop: false,
      child: Material(type: MaterialType.transparency, child: child),
    ),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class StarsRow extends StatelessWidget {
  const StarsRow({super.key, required this.stars, this.size = 52});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.06),
            child: Icon(
              i < stars ? Icons.star_rounded : Icons.star_rounded,
              size: size + (i == 1 ? 6 : 0),
              color: i < stars
                  ? PigTheme.honey
                  : PigTheme.cocoa.withValues(alpha: 0.15),
            ),
          ),
      ],
    );
  }
}

class CoinRewardRow extends StatelessWidget {
  const CoinRewardRow({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.monetization_on_rounded, color: PigTheme.honey, size: 28),
        const SizedBox(width: 6),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: coins),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) =>
              LText('+$value', style: titleStyle(size: 24)),
        ),
      ],
    );
  }
}

class WinPopup extends StatelessWidget {
  const WinPopup({
    super.key,
    required this.level,
    required this.stars,
    required this.coins,
    required this.onNext,
    required this.onHome,
  });

  final int level;
  final int stars;
  final int coins;
  final VoidCallback onNext;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _ConfettiPainter()),
              ),
            ),
            SoftCard(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: StaggeredColumn(
                children: [
                  const ChameleonMascot(size: 96, mood: MascotMood.celebrate),
                  const SizedBox(height: 4),
                  LText(
                    'LEVEL $level CLEARED',
                    style: titleStyle(size: 13, color: PigTheme.coral),
                  ),
                  const SizedBox(height: 6),
                  LText('Wool collected!', style: titleStyle(size: 26)),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.4, end: 1),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: StarsRow(stars: stars),
                  ),
                  const SizedBox(height: 14),
                  CoinRewardRow(coins: coins),
                  const SizedBox(height: 18),
                  ChunkyButton(
                    label: 'NEXT LEVEL',
                    color: PigTheme.mint,
                    width: 260,
                    onTap: onNext,
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: onHome,
                    child: LText(
                      'Back to home',
                      style: bodyStyle(color: PigTheme.cocoaSoft),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  static const List<Color> _colors = [
    PigTheme.coral,
    PigTheme.honey,
    PigTheme.mint,
    PigTheme.sky,
    PigTheme.lilac,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < 46; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      paint.color = _colors[i % _colors.length].withValues(alpha: 0.8);
      if (i.isEven) {
        canvas.drawCircle(Offset(x, y), 2.5 + rng.nextDouble() * 2.5, paint);
      } else {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(rng.nextDouble() * math.pi);
        canvas.drawRect(const Rect.fromLTWH(-5, -2, 10, 4), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FailPopup extends StatelessWidget {
  const FailPopup({
    super.key,
    required this.onRetry,
    required this.onRevive,
    required this.onHome,
    required this.canRevive,
    this.reviveCostLabel = 'Watch demo ad',
  });

  final VoidCallback onRetry;
  final VoidCallback onRevive;
  final VoidCallback onHome;
  final bool canRevive;
  final String reviveCostLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: SoftCard(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LText('Stockroom jammed!', style: titleStyle(size: 24)),
              const SizedBox(height: 6),
              LText(
                'No column can take that yarn.',
                style: bodyStyle(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              ChunkyButton(
                label: 'RETRY',
                color: PigTheme.coral,
                width: 260,
                icon: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onTap: onRetry,
              ),
              const SizedBox(height: 10),
              ChunkyButton(
                label: canRevive ? 'REVIVE' : 'NO REVIVE LEFT',
                color: PigTheme.mint,
                width: 260,
                enabled: canRevive,
                icon: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onTap: onRevive,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: onHome,
                child: LText(
                  'Quit level',
                  style: bodyStyle(color: PigTheme.cocoaSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PausePopup extends StatelessWidget {
  const PausePopup({
    super.key,
    required this.app,
    required this.onResume,
    required this.onRestart,
    required this.onQuit,
  });

  final AppState app;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final save = app.save;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: SoftCard(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LText('Paused', style: titleStyle(size: 26)),
              const SizedBox(height: 14),
              _ToggleRow(
                label: 'Sound',
                icon: save.soundOn
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                value: save.soundOn,
                onTap: app.toggleSound,
              ),
              _ToggleRow(
                label: 'Music',
                icon: Icons.music_note_rounded,
                value: save.musicOn,
                onTap: app.toggleMusic,
              ),
              _ToggleRow(
                label: 'Vibration',
                icon: Icons.vibration_rounded,
                value: save.vibrateOn,
                onTap: app.toggleVibrate,
              ),
              const SizedBox(height: 12),
              ChunkyButton(
                label: 'RESUME',
                color: PigTheme.mint,
                width: 240,
                onTap: onResume,
              ),
              const SizedBox(height: 10),
              ChunkyButton(
                label: 'RESTART',
                color: PigTheme.honey,
                width: 240,
                height: 50,
                fontSize: 17,
                onTap: onRestart,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: onQuit,
                child: LText(
                  'Quit level',
                  style: bodyStyle(color: PigTheme.cocoaSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: PigTheme.cocoa, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: LText(
                label,
                style: bodyStyle(size: 16, color: PigTheme.cocoa),
              ),
            ),
            Container(
              width: 46,
              height: 26,
              decoration: BoxDecoration(
                color: value
                    ? PigTheme.mint
                    : PigTheme.cocoa.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(13),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 150),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.all(3),
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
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

/// Clearly labelled placeholder for a rewarded ad.
class DemoAdDialog extends StatefulWidget {
  const DemoAdDialog({super.key, this.seconds = 3});

  final int seconds;

  @override
  State<DemoAdDialog> createState() => _DemoAdDialogState();
}

class _DemoAdDialogState extends State<DemoAdDialog> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: SoftCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [PigTheme.lilac, PigTheme.sky],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: Icon(
                    Icons.movie_rounded,
                    size: 54,
                    color: Colors.white70,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              LText('Demo ad placeholder', style: titleStyle(size: 18)),
              const SizedBox(height: 4),
              LText(
                'Pigmara ships without ad SDKs. This stand-in keeps the reward flow.',
                style: bodyStyle(size: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ChunkyButton(
                label: _left > 0 ? 'Please wait $_left' : 'CLAIM REWARD',
                color: _left > 0 ? PigTheme.honey : PigTheme.mint,
                enabled: _left <= 0,
                width: 240,
                onTap: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NoHeartsPopup extends StatelessWidget {
  const NoHeartsPopup({super.key, required this.app, required this.onClose});

  final AppState app;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final next = app.nextHeartAt;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: SoftCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: PigTheme.coral,
                size: 46,
              ),
              const SizedBox(height: 8),
              LText('No hearts left', style: titleStyle(size: 24)),
              const SizedBox(height: 4),
              if (next == null)
                LText('Hearts are full', style: bodyStyle())
              else
                CountdownText(
                  target: next,
                  prefix: 'Next heart in ',
                  style: bodyStyle(),
                ),
              const SizedBox(height: 16),
              ChunkyButton(
                label: 'REFILL 5 HEARTS',
                color: PigTheme.coral,
                width: 250,
                fontSize: 16,
                enabled: !app.heartsFull,
                onTap: () {
                  if (app.heartsFull) return;
                  if (app.spendCoins(300)) {
                    app.refillHearts();
                    onClose();
                  }
                },
              ),
              TextButton(
                onPressed: onClose,
                child: LText('Later', style: bodyStyle()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
