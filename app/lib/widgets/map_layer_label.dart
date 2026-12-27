import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/map_layer.dart';
import '../services/atlas_text.dart';
import 'map_legend.dart';

/// The small plate in the map's top-left corner: layer name and legend.
class MapLayerLabel extends StatelessWidget {
  const MapLayerLabel({super.key, required this.layer});

  final MapLayer layer;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IgnorePointer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: p.card.withAlpha(245),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: p.line),
            ),
            child: Text(layer.label.toUpperCase(), style: AtlasText.display(p.ink, size: 11, spacing: 1.8)),
          ),
          MapLegend(layer: layer),
        ],
      ),
    );
  }
}
