import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';
import 'theme_toggle_button.dart';

/// The wordmark row at the top of the atlas, with the day / night button.
class AtlasHeader extends StatelessWidget {
  const AtlasHeader({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Row(
          children: [
            Icon(Icons.explore_outlined, color: p.leafGold, size: 22),
            const SizedBox(width: 10),
            Text('WORLDSMITH', style: AtlasText.display(p.gold, size: 13, weight: FontWeight.w700, spacing: 3.4)),
            const Spacer(),
            ThemeToggleButton(onPressed: onToggleTheme),
          ],
        ),
      ),
    );
  }
}
