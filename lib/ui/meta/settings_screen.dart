import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/app_info.dart';
import '../../data/achievements.dart';
import '../../data/app_state.dart';
import '../game/stage_theme.dart';
import '../game/game_popups.dart';
import '../theme.dart';
import '../widgets/chunky_button.dart';
import '../widgets/pills.dart';
import 'profile_dialog.dart';
import '../widgets/localized_text.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _showText(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return showGameDialog<void>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LText(title, style: titleStyle(size: 20)),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: LText(body, style: bodyStyle(size: 13)),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ChunkyButton(
                    label: 'GOT IT',
                    color: PigTheme.mint,
                    width: 180,
                    height: 44,
                    fontSize: 15,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, AppState app) async {
    final value = await showGameDialog<String>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LText('Language', style: titleStyle(size: 20)),
                const SizedBox(height: 12),
                ChunkyButton(
                  label: 'English',
                  color: PigTheme.mint,
                  width: 230,
                  onTap: () => Navigator.of(context).pop('en'),
                ),
                const SizedBox(height: 8),
                ChunkyButton(
                  label: 'Bahasa Indonesia',
                  color: PigTheme.honey,
                  width: 230,
                  fontSize: 15,
                  onTap: () => Navigator.of(context).pop('id'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (value != null) app.setLanguage(value);
  }

  Future<void> _pickStageTheme(BuildContext context, AppState app) async {
    final value = await showGameDialog<int>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LText('Stage theme', style: titleStyle(size: 20)),
                const SizedBox(height: 4),
                LText(
                  'Finish a card set to unlock its theme.',
                  style: bodyStyle(size: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ChunkyButton(
                  label: 'Auto',
                  color: PigTheme.mint,
                  width: 240,
                  onTap: () => Navigator.of(context).pop(-1),
                ),
                for (var i = 0; i < stageThemeNames.length; i++) ...[
                  const SizedBox(height: 8),
                  ChunkyButton(
                    label: stageThemeNames[i],
                    color: PigTheme.honey,
                    width: 240,
                    enabled: app.isStageThemeUnlocked(i),
                    onTap: () => Navigator.of(context).pop(i),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (value != null) app.setStageTheme(value);
  }

  Future<void> _confirmReset(BuildContext context) async {
    final app = AppScope.of(context);
    final ok = await showGameDialog<bool>(
      context,
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_rounded,
                  color: PigTheme.coral,
                  size: 44,
                ),
                const SizedBox(height: 8),
                LText('Reset progress?', style: titleStyle(size: 20)),
                const SizedBox(height: 4),
                LText(
                  'Every level, coin and card will be lost.',
                  style: bodyStyle(size: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                ChunkyButton(
                  label: 'RESET',
                  color: PigTheme.coral,
                  width: 210,
                  onTap: () => Navigator.of(context).pop(true),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: LText('Keep my progress', style: bodyStyle()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true) app.resetProgress();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final save = app.save;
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
                  Expanded(
                    child: LText(
                      'Settings',
                      style: titleStyle(size: 24),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SectionTitle(title: 'Preferences'),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    trailing: app.save.playerName,
                    onTap: () => showProfile(context, app),
                  ),
                  _SettingTile(
                    icon: Icons.volume_up_rounded,
                    title: 'Sound effects',
                    value: save.soundOn,
                    onTap: app.toggleSound,
                  ),
                  _SettingTile(
                    icon: Icons.music_note_rounded,
                    title: 'Music',
                    value: save.musicOn,
                    onTap: app.toggleMusic,
                  ),
                  _SettingTile(
                    icon: Icons.vibration_rounded,
                    title: 'Vibration',
                    value: save.vibrateOn,
                    onTap: app.toggleVibrate,
                  ),
                  _SettingTile(
                    icon: Icons.threed_rotation_rounded,
                    title: 'Auto rotate sculptures',
                    value: save.autoRotate,
                    onTap: app.toggleAutoRotate,
                  ),
                  _SettingTile(
                    icon: Icons.visibility_rounded,
                    title: 'Colorblind letters',
                    value: save.colorblindMode,
                    onTap: app.toggleColorblindMode,
                  ),
                  _InfoTile(
                    icon: Icons.translate_rounded,
                    title: 'Language',
                    trailing: save.language == 'id'
                        ? 'Bahasa Indonesia'
                        : 'English',
                    onTap: () => _pickLanguage(context, app),
                  ),
                  _InfoTile(
                    icon: Icons.palette_rounded,
                    title: 'Stage theme',
                    trailing: save.stageTheme < 0
                        ? 'Auto'
                        : stageThemeNames[save.stageTheme],
                    onTap: () => _pickStageTheme(context, app),
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'About'),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.info_rounded,
                    title: 'Version',
                    trailing: appVersion,
                  ),
                  _InfoTile(
                    icon: Icons.shield_rounded,
                    title: 'Privacy Policy',
                    onTap: () => _showText(
                      context,
                      title: 'Privacy Policy',
                      body:
                          'Pigmara is designed to be private by default.\n\n'
                          'All game progress is stored only on your device. '
                          'Pigmara does not create accounts, does not upload '
                          'your data and does not include third-party '
                          'advertising or tracking SDKs.\n\n'
                          'If you uninstall the app, your local progress is '
                          'deleted together with it.',
                    ),
                  ),
                  _InfoTile(
                    icon: Icons.gavel_rounded,
                    title: 'Terms of Service',
                    onTap: () => _showText(
                      context,
                      title: 'Terms of Service',
                      body:
                          'Pigmara is provided as-is for personal '
                          'entertainment.\n\n'
                          'The game, its art, sounds and code are the '
                          'property of their authors. You may not resell or '
                          'redistribute the application without permission.\n\n'
                          'In-app purchases shown in this build are demos '
                          'and never charge real money.',
                    ),
                  ),
                  _InfoTile(
                    icon: Icons.groups_rounded,
                    title: 'Credits',
                    onTap: () => _showText(
                      context,
                      title: 'Credits',
                      body:
                          'Pigmara is an original game.\n\n'
                          'Design, code and art: the Pigmara team.\n'
                          'Built with Flutter and the Dart 3D tools in this '
                          'repository.',
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Stats'),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.flag_rounded,
                    title: 'Levels won',
                    trailing: '${save.levelsWon}',
                  ),
                  _InfoTile(
                    icon: Icons.star_rounded,
                    title: 'Stars',
                    trailing: '${save.totalStars}',
                  ),
                  _InfoTile(
                    icon: Icons.style_rounded,
                    title: 'Cards',
                    trailing: '${save.ownedCards.length}',
                  ),
                  _InfoTile(
                    icon: Icons.photo_library_rounded,
                    title: 'Postcards',
                    trailing: '${save.postcards}',
                  ),
                  _InfoTile(
                    icon: Icons.local_fire_department_rounded,
                    title: 'Best win streak',
                    trailing: '${save.maxWinningStreak}',
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Achievements'),
                  const SizedBox(height: 10),
                  for (final achievement in achievements)
                    _InfoTile(
                      icon: Icons.emoji_events_rounded,
                      title: achievement.title,
                      trailing: achievement.isDone(save)
                          ? 'Done'
                          : '${achievement.progressOf(save)}/'
                                '${achievement.target}',
                    ),
                  const SizedBox(height: 18),
                  const SectionTitle(title: 'Danger zone'),
                  const SizedBox(height: 10),
                  _InfoTile(
                    icon: Icons.delete_forever_rounded,
                    title: 'Reset progress',
                    danger: true,
                    onTap: () => _confirmReset(context),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: LText(
                      'Pigmara $appVersion',
                      style: bodyStyle(size: 12),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: PigTheme.cocoa.withValues(alpha: 0.06),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: PigTheme.cocoaSoft, size: 22),
            const SizedBox(width: 12),
            Expanded(child: LText(title, style: titleStyle(size: 14))),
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

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: danger ? PigTheme.coral.withValues(alpha: 0.10) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: danger
                ? PigTheme.coral.withValues(alpha: 0.3)
                : PigTheme.cocoa.withValues(alpha: 0.06),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: danger ? PigTheme.coral : PigTheme.cocoaSoft,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LText(
                title,
                style: titleStyle(
                  size: 14,
                  color: danger ? PigTheme.coral : PigTheme.cocoa,
                ),
              ),
            ),
            if (trailing != null) LText(trailing!, style: bodyStyle(size: 13)),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: PigTheme.cocoa.withValues(alpha: 0.35),
              ),
          ],
        ),
      ),
    );
  }
}
