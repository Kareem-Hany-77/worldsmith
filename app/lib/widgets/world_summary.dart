import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/world_data.dart';
import '../services/atlas_text.dart';

/// The big seed name with the land share and landmass count beside it.
class WorldSummary extends StatelessWidget {
  const WorldSummary({super.key, required this.world});

  final WorldData? world;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final w = world;
    final land = w == null ? '--' : '${(w.landFraction * 100).round()}%';
    final masses = w == null ? '--' : '${w.landmasses.length}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('THE WORLD OF', style: AtlasText.label(p.softInk)),
                const SizedBox(height: 2),
                Text(
                  (w?.seed ?? '...').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtlasText.display(p.ink, size: 34),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Stat(value: land, label: 'land'),
              _Stat(value: masses, label: 'landmasses'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: value, style: AtlasText.body(p.ink, size: 12).copyWith(fontWeight: FontWeight.w600)),
        TextSpan(text: ' $label', style: AtlasText.body(p.softInk, size: 12)),
      ]),
    );
  }
}
