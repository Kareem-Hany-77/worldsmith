// ignore_for_file: prefer_initializing_formals

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import 'theme_builder.dart';

/// Holds whether the atlas is in day or night mode and tells the app to
/// rebuild when it changes.
class ThemeService extends ChangeNotifier {
  ThemeService({AtlasMode mode = AtlasMode.day}) : _mode = mode;

  AtlasMode _mode;

  AtlasMode get mode => _mode;
  AtlasPalette get palette => AtlasPalette.of(_mode);
  ThemeData get themeData => buildAtlasTheme(palette);

  void toggle() => setMode(_mode == AtlasMode.day ? AtlasMode.night : AtlasMode.day);

  void setMode(AtlasMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }
}
