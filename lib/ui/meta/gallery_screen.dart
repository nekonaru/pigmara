import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/app_state.dart';
import '../../game/level_generator.dart';
import '../../render/wool_scene.dart';
import '../theme.dart';
import '../widgets/mascot.dart';
import '../widgets/localized_text.dart';

/// Every sculpture the player has already completed, with a 3D viewer.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final levels = app.save.starsByLevel.keys.toList()..sort();
    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: PigTheme.cocoa,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  LText('Gallery', style: titleStyle(size: 24)),
                ],
              ),
            ),
            Expanded(
              child: levels.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const ChameleonMascot(size: 120),
                          const SizedBox(height: 8),
                          LText(
                            'No sculptures yet',
                            style: titleStyle(size: 20),
                          ),
                          const SizedBox(height: 4),
                          LText(
                            'Clear a level to unlock it here.',
                            style: bodyStyle(size: 13),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.25,
                          ),
                      itemCount: levels.length,
                      itemBuilder: (context, i) {
                        final level = levels[i];
                        final stars = app.save.starsByLevel[level] ?? 0;
                        return _GalleryCard(
                          levelNumber: level,
                          stars: stars,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GalleryViewer(levelNumber: level),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({
    required this.levelNumber,
    required this.stars,
    required this.onTap,
  });

  final int levelNumber;
  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spec = specForLevel(levelNumber);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: PigTheme.cocoa.withValues(alpha: 0.06),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LText('Level $levelNumber', style: titleStyle(size: 16)),
            const SizedBox(height: 2),
            LText(spec.shapeName, style: bodyStyle(size: 12)),
            const Spacer(),
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: PigTheme.honey,
                    size: 18,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A complete sculpture you can spin around.
class GalleryViewer extends StatefulWidget {
  const GalleryViewer({super.key, required this.levelNumber});

  final int levelNumber;

  @override
  State<GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<GalleryViewer>
    with SingleTickerProviderStateMixin {
  late final WoolSceneState _scene = WoolSceneState()
    ..reset(LevelGenerator.generate(widget.levelNumber));
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
      _last = elapsed;
      _scene.tick(dt);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: PigTheme.cocoa,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  LText(
                    'Level ${widget.levelNumber}',
                    style: titleStyle(size: 22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleUpdate: (details) => _scene.rotateBy(
                  details.focalPointDelta.dx * 0.009,
                  details.focalPointDelta.dy * 0.009,
                ),
                child: CustomPaint(
                  painter: WoolPainter(_scene),
                  size: Size.infinite,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: LText(
                'Drag to spin',
                style: bodyStyle(size: 12, color: PigTheme.cocoaSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
