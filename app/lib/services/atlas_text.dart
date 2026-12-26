import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The two typefaces of the atlas: Cinzel for titles and labels, Lora for
/// reading. Each helper takes the colour so widgets stay theme-aware.
class AtlasText {
  const AtlasText._();

  static TextStyle display(Color color, {double size = 16, FontWeight weight = FontWeight.w600, double spacing = 0}) {
    return GoogleFonts.cinzel(
      color: color,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: 1.15,
    );
  }

  static TextStyle label(Color color, {double size = 11}) {
    return display(color, size: size, weight: FontWeight.w600, spacing: size * 0.2);
  }

  static TextStyle body(Color color, {double size = 14}) {
    return GoogleFonts.lora(color: color, fontSize: size, height: 1.4);
  }

  static TextStyle italic(Color color, {double size = 13}) {
    return GoogleFonts.lora(
      color: color,
      fontSize: size,
      height: 1.4,
      fontStyle: FontStyle.italic,
    );
  }
}
