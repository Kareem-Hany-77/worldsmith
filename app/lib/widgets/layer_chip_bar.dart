import 'package:flutter/material.dart';

import '../models/map_layer.dart';
import 'layer_chip.dart';

/// The row of map layers. Scrolls sideways on a phone; wraps on a wide screen.
class LayerChipBar extends StatelessWidget {
  const LayerChipBar({super.key, required this.layer, required this.onPick, this.wrap = false});

  final MapLayer layer;
  final ValueChanged<MapLayer> onPick;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final chips = [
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
