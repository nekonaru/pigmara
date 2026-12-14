import 'package:flutter/material.dart';

import '../../data/live_ops.dart';
import '../../game/palette.dart';
import '../theme.dart';

/// Round player avatar: a wool color plus a symbol.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.index, this.size = 42});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = avatarStyles[index % avatarStyles.length];
    final color = woolPalette[style.colorId % woolPalette.length].color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.35)!, color],
        ),
        border: Border.all(color: Colors.white, width: size * 0.06),
        boxShadow: const [
          BoxShadow(
            color: PigTheme.shadow,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Icon(style.icon, color: Colors.white, size: size * 0.52),
    );
  }
}
