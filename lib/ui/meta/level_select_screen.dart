import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/app_state.dart';
import '../../game/level_generator.dart';
import '../game/game_popups.dart';
import '../game/level_loading_screen.dart';
import '../navigation.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/localized_text.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  static const int _pageSize = 60;
  int _page = 0;

  Future<void> _open(int level, AppState app) async {
    if (!app.isLevelUnlocked(level)) return;
    if (app.save.hearts <= 0) {
      await showGameDialog<void>(
        context,
        NoHeartsPopup(app: app, onClose: () => Navigator.of(context).pop()),
      );
      return;
    }
    if (!mounted) return;
    await Navigator.of(context)
        .push(pigRoute(LevelLoadingScreen(app: app, levelNumber: level)));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final save = app.save;
    const total = 340;
    final pages = (total / _pageSize).ceil();
    final start = _page * _pageSize + 1;
    final end = ((_page + 1) * _pageSize).clamp(1, total);

    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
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
                  Expanded(
                    child: LText(
                      'Levels',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: PigTheme.honey,
                        size: 22,
                      ),
                      const SizedBox(width: 3),
                      LText('${save.totalStars}', style: titleStyle(size: 16)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                itemCount: end - start + 1,
                itemBuilder: (context, index) {
                  final number = start + index;
                  final unlocked = app.isLevelUnlocked(number);
                  final stars = save.starsByLevel[number] ?? 0;
                  final spec = specForLevel(number);
                  final typeColor = switch (spec.levelType) {
                    1 => PigTheme.honey,
                    2 => PigTheme.coral,
                    _ => PigTheme.mint,
                  };
                  return GestureDetector(
                    onTap: () => _open(number, app),
                    child: Container(
                      decoration: BoxDecoration(
                        color: unlocked
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(14),
                        border: number == save.currentLevel
                            ? Border.all(color: PigTheme.coral, width: 2.5)
                            : Border.all(
                                color: PigTheme.cocoa.withValues(alpha: 0.06),
                                width: 2,
                              ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!unlocked)
                            Icon(
                              Icons.lock_rounded,
                              color: PigTheme.cocoa.withValues(alpha: 0.3),
                              size: 18,
                            )
                          else
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: typeColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          const SizedBox(height: 4),
                          LText(
                            '$number',
                            style: titleStyle(
                              size: 15,
                              color: unlocked
                                  ? PigTheme.cocoa
                                  : PigTheme.cocoa.withValues(alpha: 0.35),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < 3; i++)
                                Icon(
                                  Icons.star_rounded,
                                  size: 9,
                                  color: i < stars
                                      ? PigTheme.honey
                                      : PigTheme.cocoa.withValues(alpha: 0.12),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: ChunkyButton(
                      label: 'PREV',
                      color: PigTheme.cocoaSoft,
                      height: 46,
                      fontSize: 14,
                      enabled: _page > 0,
                      onTap: () => setState(() => _page--),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: LText(
                      '$start - $end of $total',
                      style: bodyStyle(size: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChunkyButton(
                      label: 'NEXT',
                      color: PigTheme.sky,
                      height: 46,
                      fontSize: 14,
                      enabled: _page < pages - 1,
                      onTap: () => setState(() => _page++),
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
