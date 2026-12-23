import 'package:flutter/material.dart';

/// Spacing scale shared by every screen.
class PigSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii.
class PigRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
}

/// Motion tokens: one vocabulary for every animation in the app.
class PigMotion {
  static const Duration quick = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 320);
  static const Duration celebrate = Duration(milliseconds: 520);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve pop = Curves.easeOutBack;
  static const Curve exit = Curves.easeIn;
}

/// Cozy candy palette shared by every screen.
class PigTheme {
  PigTheme._();

  static const Color cream = Color(0xFFFFF4E4);
  static const Color paper = Color(0xFFFFFDF8);
  static const Color cocoa = Color(0xFF43291F);
  static const Color cocoaSoft = Color(0xFF7A5A4A);
  static const Color coral = Color(0xFFFF6F7D);
  static const Color coralDark = Color(0xFFD94E5D);
  static const Color mint = Color(0xFF57C99B);
  static const Color mintDark = Color(0xFF3AA37A);
  static const Color sky = Color(0xFF5FA8F5);
  static const Color skyDark = Color(0xFF3D7FC7);
  static const Color honey = Color(0xFFFFB648);
  static const Color honeyDark = Color(0xFFD98F26);
  static const Color lilac = Color(0xFFB79CF7);
  static const Color lilacDark = Color(0xFF8E70D6);
  static const Color pink = Color(0xFFF7A8D8);
  static const Color blush = Color(0xFFFFD9DE);
  static const Color shadow = Color(0x2E43291F);

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: coral,
            brightness: Brightness.light,
          ).copyWith(
            primary: coral,
            secondary: mint,
            surface: paper,
            onSurface: cocoa,
          ),
      scaffoldBackgroundColor: cream,
      fontFamily: 'Nunito',
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: cocoa, displayColor: cocoa),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}

/// The display font style used for titles and buttons.
TextStyle titleStyle({
  double size = 28,
  Color color = PigTheme.cocoa,
  double spacing = 0.5,
}) => TextStyle(
  fontFamily: 'Fredoka',
  fontSize: size,
  fontWeight: FontWeight.w900,
  color: color,
  letterSpacing: spacing,
  height: 1.05,
);

TextStyle bodyStyle({
  double size = 15,
  Color color = PigTheme.cocoaSoft,
  FontWeight weight = FontWeight.w600,
}) => TextStyle(
  fontFamily: 'Nunito',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.3,
);
