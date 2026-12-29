import 'package:flutter/material.dart';

import '../models/map_layer.dart';
import 'layer_chip.dart';

/// The row of map layers, with a Realms toggle in front when the world has a
/// history. Scrolls sideways on a phone; wraps on a wide screen.
class LayerChipBar extends StatelessWidget {
  const LayerChipBar({
    super.key,
    required this.layer,
    required this.onPick,
    this.wrap = false,
    this.showRealms,
    this.onToggleRealms,
  });

  final MapLayer layer;
  final ValueChanged<MapLayer> onPick;
  final bool wrap;

  /// Null hides the Realms chip (a world without history has no realms).
  final bool? showRealms;
  final VoidCallback? onToggleRealms;

  @override
  Widget build(BuildContext context) {
    final chips = [
      if (showRealms != null)
        LayerChip(
          label: 'Realms',
          icon: Icons.flag_outlined,
          selected: showRealms!,
          onTap: onToggleRealms ?? () {},
        ),
      for (final l in MapLayer.values)
        LayerChip(label: l.label, selected: l == layer, onTap: () => onPick(l)),
    ];
    if (wrap) {
      return Wrap(spacing: 8, runSpacing: 0, children: chips);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final chip in chips) Padding(padding: const EdgeInsets.only(right: 8), child: chip),
        ],
      ),
    );
  }
}
