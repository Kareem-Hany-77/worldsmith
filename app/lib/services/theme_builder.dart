import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import 'atlas_text.dart';

/// Turns an [AtlasPalette] into a Flutter [ThemeData].
ThemeData buildAtlasTheme(AtlasPalette p) {
  final scheme = ColorScheme(
    brightness: p.isNight ? Brightness.dark : Brightness.light,
    primary: p.leafGold,
    onPrimary: p.chipOnText,
    secondary: p.gold,
    onSecondary: p.chipOnText,
    error: const Color(0xFFA63D2F),
    onError: Colors.white,
    surface: p.card,
    onSurface: p.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    canvasColor: p.paper,
    dividerColor: p.line,
    textTheme: TextTheme(
      headlineMedium: AtlasText.display(p.ink, size: 30),
      titleLarge: AtlasText.display(p.ink, size: 20),
      titleMedium: AtlasText.display(p.ink, size: 16),
      labelLarge: AtlasText.label(p.gold, size: 12),
      bodyLarge: AtlasText.body(p.ink, size: 16),
      bodyMedium: AtlasText.body(p.ink),
      bodySmall: AtlasText.italic(p.softInk, size: 12),
    ),
    extensions: [p],
  );
}
