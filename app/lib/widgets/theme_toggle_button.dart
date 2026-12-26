import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';

/// The sun / moon button that flips between day and night.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      onPressed: onPressed,
      tooltip: p.isNight ? 'Switch to day' : 'Switch to night',
      iconSize: 22,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      color: p.gold,
      icon: Icon(p.isNight ? Icons.wb_sunny_outlined : Icons.nightlight_outlined),
    );
  }
}
