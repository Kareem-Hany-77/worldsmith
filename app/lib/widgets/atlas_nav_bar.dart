import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/nav_tab.dart';
import 'nav_item.dart';

/// The bottom bar: Atlas, Chronicle, New World.
class AtlasNavBar extends StatelessWidget {
  const AtlasNavBar({super.key, required this.tab, required this.onPick});

  final NavTab tab;
  final ValueChanged<NavTab> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.line)),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, -3))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final t in NavTab.values) NavItem(tab: t, selected: t == tab, onTap: () => onPick(t)),
          ],
        ),
      ),
    );
  }
}
