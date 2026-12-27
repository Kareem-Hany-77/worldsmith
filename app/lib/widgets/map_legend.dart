import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/map_layer.dart';
import '../services/atlas_text.dart';
import '../services/map_ramps.dart';

/// The gradient strip for relief, climate and rainfall. Biomes have none.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key, required this.layer});

  final MapLayer layer;

  @override
  Widget build(BuildContext context) {
    final legend = MapRamps.legendFor(layer);
    if (legend == null) return const SizedBox.shrink();
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      width: 118,
      padding: const EdgeInsets.fromLTRB(7, 5, 7, 4),
      decoration: BoxDecoration(
        color: p.card.withAlpha(245),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: p.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: LinearGradient(colors: legend.ramp.colors(7)),
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(legend.left, style: AtlasText.body(p.softInk, size: 10)),
              Text(legend.right, style: AtlasText.body(p.softInk, size: 10)),
            ],
          ),
        ],
      ),
    );
  }
}
