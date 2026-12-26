import 'package:flutter_test/flutter_test.dart';
import 'package:app/models/atlas_palette.dart';
import 'package:app/services/theme_service.dart';

void main() {
  test('starts in day mode and toggles to night and back', () {
    final theme = ThemeService();
    expect(theme.mode, AtlasMode.day);
    theme.toggle();
    expect(theme.mode, AtlasMode.night);
    theme.toggle();
    expect(theme.mode, AtlasMode.day);
  });

  test('notifies listeners only when the mode really changes', () {
    final theme = ThemeService();
    var calls = 0;
    theme.addListener(() => calls++);
    theme.setMode(AtlasMode.day);
    theme.setMode(AtlasMode.night);
    expect(calls, 1);
  });

  test('night mode uses the night palette', () {
    final theme = ThemeService(mode: AtlasMode.night);
    expect(theme.palette.isNight, isTrue);
    expect(theme.palette.paper, AtlasPalette.night.paper);
  });
}