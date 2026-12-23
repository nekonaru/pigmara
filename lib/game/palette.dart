import 'dart:ui' show Color;

/// A wool color used by both the 3D renderer and the UI.
class WoolColor {
  const WoolColor(this.name, this.argb);

  final String name;
  final int argb;

  Color get color => Color(argb);
}

/// Original palette for Pigmara. Names are used in level descriptions.
const List<WoolColor> woolPalette = [
  WoolColor('Cherry', 0xFFF24B5C),
  WoolColor('Tangerine', 0xFFFF8A3D),
  WoolColor('Honey', 0xFFFFB648),
  WoolColor('Sunbeam', 0xFFFFD84D),
  WoolColor('Lime', 0xFFB5E05A),
  WoolColor('Fern', 0xFF5FC26A),
  WoolColor('Mint', 0xFF6FD8B0),
  WoolColor('Lagoon', 0xFF38C4B8),
  WoolColor('Aqua', 0xFF4ECBF2),
  WoolColor('Sky', 0xFF5FA8F5),
  WoolColor('Cobalt', 0xFF4D6DF0),
  WoolColor('Iris', 0xFF6A5BE8),
  WoolColor('Violet', 0xFF9B6BF2),
  WoolColor('Grape', 0xFFC46FF0),
  WoolColor('Bubblegum', 0xFFF27BBE),
  WoolColor('Blossom', 0xFFF26A8D),
  WoolColor('Cocoa', 0xFFB07A4F),
  WoolColor('Vanilla', 0xFFF6E7C8),
  WoolColor('Snow', 0xFFFFF9F2),
  WoolColor('Pebble', 0xFFA9B0BC),
];

int paletteArgb(int id) => woolPalette[id % woolPalette.length].argb;

/// Dark or light ink that stays readable on top of [color].
Color inkFor(Color color) => color.computeLuminance() > 0.45
    ? const Color(0xFF3D2A1F)
    : const Color(0xFFFFFFFF);

/// A unique letter per color, shown in colorblind mode.
String colorLetter(int id) => String.fromCharCode(65 + id % 26);
