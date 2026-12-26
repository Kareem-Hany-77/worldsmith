import 'package:flutter/material.dart';

enum AtlasMode { day, night }

/// The Ancient Atlas colours, in a day (parchment) and night (lamplight) set.
/// Stored on the ThemeData as an extension: `context.palette`.
class AtlasPalette extends ThemeExtension<AtlasPalette> {
  const AtlasPalette({
    required this.mode,
    required this.paper,
    required this.card,
    required this.ink,
    required this.softInk,
    required this.gold,
    required this.leafGold,
    required this.line,
    required this.track,
    required this.chipOn,
    required this.chipOnText,
    required this.shadow,
  });

  final AtlasMode mode;
  final Color paper;
  final Color card;
  final Color ink;
  final Color softInk;
  final Color gold;
  final Color leafGold;
  final Color line;
  final Color track;
  final Color chipOn;
  final Color chipOnText;
  final Color shadow;

  bool get isNight => mode == AtlasMode.night;

  static const day = AtlasPalette(
    mode: AtlasMode.day,
    paper: Color(0xFFECDFBD),
    card: Color(0xFFF5ECD3),
    ink: Color(0xFF3A2812),
    softInk: Color(0xFF6A5030),
    gold: Color(0xFF7A520C),
    leafGold: Color(0xFFB8862C),
    line: Color(0xFF8A6A2F),
    track: Color(0xFFCDB98A),
    chipOn: Color(0xFF4A3112),
    chipOnText: Color(0xFFF5E9C8),
    shadow: Color(0x384A3112),
  );

  static const night = AtlasPalette(
    mode: AtlasMode.night,
    paper: Color(0xFF14100C),
    card: Color(0xFF1F1913),
    ink: Color(0xFFF1E4C3),
    softInk: Color(0xFFC2AA7E),
    gold: Color(0xFFE4B45C),
    leafGold: Color(0xFFE4B45C),
    line: Color(0xFF6B5226),
    track: Color(0xFF3A2D1C),
    chipOn: Color(0xFFE4B45C),
    chipOnText: Color(0xFF1A1208),
    shadow: Color(0x8C000000),
  );

  static AtlasPalette of(AtlasMode mode) =>
      mode == AtlasMode.night ? night : day;

  @override
  AtlasPalette copyWith({AtlasMode? mode}) => of(mode ?? this.mode);

  @override
  AtlasPalette lerp(ThemeExtension<AtlasPalette>? other, double t) {
    if (other is! AtlasPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension AtlasPaletteContext on BuildContext {
  AtlasPalette get palette => Theme.of(this).extension<AtlasPalette>()!;
}
