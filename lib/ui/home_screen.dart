import 'package:flutter/material.dart';

import '../app.dart';
import '../data/app_state.dart';
import '../game/level_generator.dart';
import 'game/game_popups.dart';
import 'game/level_loading_screen.dart';
import 'meta/battle_pass_screen.dart';
import 'meta/cards_screen.dart';
import 'meta/daily_reward_dialog.dart';
import 'meta/gallery_screen.dart';
import 'meta/level_select_screen.dart';
import 'navigation.dart';
import 'meta/ocean_race_screen.dart';
import 'meta/pick_offer_dialog.dart';
import 'meta/profile_dialog.dart';
import 'meta/quests_screen.dart';
import 'meta/rate_dialog.dart';
import 'meta/settings_screen.dart';
import 'meta/shop_screen.dart';
import 'meta/travel_screen.dart';
import 'theme.dart';
import 'widgets/avatar.dart';
import 'widgets/chunky_button.dart';
import 'widgets/mascot.dart';
import 'widgets/pills.dart';
import 'widgets/localized_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _dailyShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowDaily());
  }

  Future<void> _maybeShowDaily() async {
    if (!mounted || _dailyShown) return;
    final app = AppScope.of(context);
    _dailyShown = true;
    if (!app.save.hasOnboarded) {
      await showWelcome(context, app);
      if (!mounted) return;
    }
    if (app.pickAvailable) {
      await showPickOffer(context, app);
      if (!mounted) return;
    }
    if (!app.dailyAvailable) return;
    await showDailyReward(context, app);
    if (!mounted) return;
    if (app.ratePromptAvailable) {
      await showRatePrompt(context, app);
    }
  }

  void _push(Widget screen) {
    Navigator.of(context).push(pigRoute(screen));
  }

  Future<void> _play() async {
    final app = AppScope.of(context);
    if (app.save.currentLevel > 340) {
      await _showEndgame(app);
      return;
    }
    if (app.save.hearts <= 0) {
      await showGameDialog<void>(
        context,
        NoHeartsPopup(app: app, onClose: () => Navigator.of(context).pop()),
      );
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      pigRoute(
        LevelLoadingScreen(app: app, levelNumber: app.save.currentLevel),
      ),
    );
  }

  Future<void> _showEndgame(AppState app) async {
    await showGameDialog<void>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: PigTheme.honey,
                  size: 58,
                ),
                const SizedBox(height: 8),
                LText(
                  'All 340 levels cleared!',
                  style: titleStyle(size: 21),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                LText(
                  'You finished the album. Replay any level to chase three stars.',
                  style: bodyStyle(size: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ChunkyButton(
                  label: 'BROWSE LEVELS',
                  color: PigTheme.mint,
                  width: 240,
                  onTap: () {
                    Navigator.of(context).pop();
                    _push(const LevelSelectScreen());
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final save = app.save;
    final next = app.nextHeartAt;
    final level = specForLevel(save.currentLevel);

    return Scaffold(
      backgroundColor: PigTheme.cream,
      body: Stack(
        children: [
          _DecorDot(left: -40, top: 60, size: 150, color: PigTheme.blush),
          _DecorDot(
            right: -30,
            top: 180,
            size: 120,
            color: PigTheme.lilac.withValues(alpha: 0.4),
          ),
          _DecorDot(
            left: 30,
            bottom: 120,
            size: 90,
            color: PigTheme.mint.withValues(alpha: 0.35),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => showProfile(context, app),
                        child: PlayerAvatar(index: save.avatarIndex),
                      ),
                      const SizedBox(width: 8),
                      HeartsPill(
                        hearts: save.hearts,
                        timerTarget: next,
                        onTap: () async {
                          await showGameDialog<void>(
                            context,
                            NoHeartsPopup(
                              app: app,
                              onClose: () => Navigator.of(context).pop(),
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      CoinPill(
                        coins: save.coins,
                        onTap: () => _push(const ShopScreen()),
                      ),
                      const SizedBox(width: 10),
                      IconCircleButton(
                        icon: Icons.settings_rounded,
                        color: PigTheme.cocoaSoft,
                        onTap: () => _push(const SettingsScreen()),
                        size: 42,
                      ),
                    ],
                  ),
                  if (app.saveWarning != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: PigTheme.coral.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: PigTheme.coral,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LText(
                              app.saveWarning!,
                              style: bodyStyle(size: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ChameleonMascot(
                              size: 230,
                              mood: save.hearts == 0
                                  ? MascotMood.worried
                                  : MascotMood.happy,
                            ),
                            LText('Pigmara', style: titleStyle(size: 46)),
                            const SizedBox(height: 4),
                            LText(
                              'Sort the yarn, free the wool',
                              style: bodyStyle(size: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        QuickAction(
                          icon: Icons.card_giftcard_rounded,
                          label: 'Daily',
                          color: PigTheme.honey,
                          badge: app.dailyAvailable,
                          onTap: () => showDailyReward(context, app),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.task_alt_rounded,
                          label: 'Quests',
                          color: PigTheme.mint,
                          onTap: () => _push(const QuestsScreen()),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.storefront_rounded,
                          label: 'Shop',
                          color: PigTheme.sky,
                          onTap: () => _push(const ShopScreen()),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.style_rounded,
                          label: 'Cards',
                          color: PigTheme.lilac,
                          onTap: () => _push(const CardsScreen()),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.map_rounded,
                          label: 'Travel',
                          color: PigTheme.coral,
                          onTap: () => _push(const TravelScreen()),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.sailing_rounded,
                          label: 'Race',
                          color: const Color(0xFF4D6DF0),
                          badge: app.raceRewardPending,
                          onTap: () => _push(const OceanRaceScreen()),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.spa_rounded,
                          label: 'Zen',
                          color: PigTheme.mint,
                          onTap: () => _push(
                            LevelLoadingScreen(
                              app: app,
                              levelNumber: save.currentLevel,
                              zenMode: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.calendar_month_rounded,
                          label: 'Puzzle',
                          color: PigTheme.mint,
                          badge: app.dailyPuzzleAvailable,
                          onTap: () => _push(
                            LevelLoadingScreen(
                              app: app,
                              levelNumber: app.dailyPuzzleLevelNumber,
                              zenMode: true,
                              dailyPuzzle: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        QuickAction(
                          icon: Icons.palette_rounded,
                          label: 'Gallery',
                          color: PigTheme.honey,
                          onTap: () => _push(GalleryScreen(app: app)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (save.superCharges > 0) ...[
                    GestureDetector(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: LText(
                            'Super Mode: your next level gets an extra column and double coins.',
                            style: bodyStyle(color: Colors.white),
                          ),
                          backgroundColor: PigTheme.mint,
                          behavior: SnackBarBehavior.floating,
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [PigTheme.mint, PigTheme.sky],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: LText(
                                'SUPER MODE READY',
                                style: titleStyle(
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            LText(
                              'x${save.superCharges}',
                              style: titleStyle(size: 13, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (save.winningStreak >= 2) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: PigTheme.honey.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: PigTheme.honeyDark,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          LText(
                            'WIN STREAK x${save.winningStreak}',
                            style: titleStyle(size: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  GestureDetector(
                    onTap: () => _push(const BattlePassScreen()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [PigTheme.lilac, PigTheme.sky],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: PigTheme.shadow,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LText(
                                  'Battle Pass',
                                  style: titleStyle(
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                                LText(
                                  'Tier ${1 + save.battlePassXp ~/ 50}  ·  '
                                  '${save.battlePassXp % 50}/50 XP',
                                  style: bodyStyle(
                                    size: 11,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _push(const LevelSelectScreen()),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 52),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: PigTheme.cocoa.withValues(alpha: 0.08),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.grid_view_rounded,
                                  color: PigTheme.sky,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      LText(
                                        'LEVELS',
                                        style: titleStyle(size: 12),
                                      ),
                                      LText(
                                        '${level.shapeName} · ${save.currentLevel}',
                                        style: bodyStyle(size: 11),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => showGameDialog<void>(
                          context,
                          PiggyBankDialog(
                            app: app,
                            onClose: () => Navigator.of(context).pop(),
                          ),
                        ),
                        child: Container(
                          height: 52,
                          width: 66,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: PigTheme.cocoa.withValues(alpha: 0.08),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.savings_rounded,
                            color: PigTheme.coral,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    label: 'PLAY',
                    color: PigTheme.coral,
                    height: 72,
                    fontSize: 26,
                    width: double.infinity,
                    icon: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    onTap: _play,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorDot extends StatelessWidget {
  const _DecorDot({
    required this.size,
    required this.color,
    this.left,
    this.top,
    this.right,
    this.bottom,
  });

  final double size;
  final Color color;
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
