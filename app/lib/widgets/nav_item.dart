import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/nav_tab.dart';
import '../services/atlas_text.dart';

/// One button of the bottom bar.
class NavItem extends StatelessWidget {
  const NavItem({super.key, required this.tab, required this.selected, required this.onTap});

  final NavTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = selected ? p.gold : p.softInk;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: tab.label,
        child: InkResponse(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(tab.icon, color: color, size: 22),
                const SizedBox(height: 3),
                Text(tab.label, style: AtlasText.display(color, size: 9.5, spacing: 1.6)),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: selected ? 22 : 0,
                  height: 2,
                  color: p.leafGold,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
