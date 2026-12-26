import 'package:flutter/material.dart';

import 'screens/atlas_screen.dart';
import 'services/theme_service.dart';

void main() => runApp(const WorldsmithApp());

class WorldsmithApp extends StatefulWidget {
  const WorldsmithApp({super.key});

  @override
  State<WorldsmithApp> createState() => _WorldsmithAppState();
}

class _WorldsmithAppState extends State<WorldsmithApp> {
  final ThemeService _theme = ThemeService();

  @override
  void dispose() {
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _theme,
      builder: (context, _) => MaterialApp(
        title: 'Worldsmith',
        debugShowCheckedModeBanner: false,
        theme: _theme.themeData,
        home: AtlasScreen(themeService: _theme),
      ),
    );
  }
}
