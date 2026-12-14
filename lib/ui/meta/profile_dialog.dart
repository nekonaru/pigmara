import 'package:flutter/material.dart';

import '../../data/app_state.dart';
import '../../data/live_ops.dart';
import '../game/game_popups.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/chunky_button.dart';

Future<void> showProfile(BuildContext context, AppState app) {
  return showGameDialog<void>(context, ProfileDialog(app: app));
}

class ProfileDialog extends StatefulWidget {
  const ProfileDialog({super.key, required this.app});

  final AppState app;

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.app.save.playerName,
  );
  late int _avatar = widget.app.save.avatarIndex;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Material(
          color: Colors.transparent,
          child: SoftCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Your profile', style: titleStyle(size: 22)),
                const SizedBox(height: 4),
                Text(
                  'This name shows on leaderboards.',
                  style: bodyStyle(size: 12),
                ),
                const SizedBox(height: 14),
                PlayerAvatar(index: _avatar, size: 70),
                const SizedBox(height: 14),
                TextField(
                  controller: _name,
                  maxLength: 12,
                  textAlign: TextAlign.center,
                  style: titleStyle(size: 18),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Your name',
                    filled: true,
                    fillColor: PigTheme.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < avatarStyles.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _avatar = i),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: i == _avatar
                                  ? PigTheme.coral
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: PlayerAvatar(index: i, size: 38),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                ChunkyButton(
                  label: 'SAVE',
                  color: PigTheme.mint,
                  width: 220,
                  onTap: () {
                    widget.app.setProfile(name: _name.text, avatar: _avatar);
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: bodyStyle()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
