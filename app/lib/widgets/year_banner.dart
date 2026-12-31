import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/world_data.dart';
import '../services/atlas_text.dart';
import '../services/era_names.dart';

/// The world's name with the current year, its age and how many realms and
/// towns exist. Takes the place of the world summary when there is history.
class YearBanner extends StatelessWidget {
  const YearBanner({super.key, required this.world, required this.year});

  final WorldData world;
  final int year;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final history = world.history;
    final realms = history.aliveAt(year).length;
    final towns = history.townCountAt(year);
    final wars = history.warCountAt(year);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('THE WORLD OF ${world.seed.toUpperCase()}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AtlasText.label(p.softInk)),
                const SizedBox(height: 2),
                Text('Year $year', maxLines: 1, style: AtlasText.display(p.ink, size: 32)),
                Text(EraNames.of(year), style: AtlasText.italic(p.gold, size: 14)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Count(value: realms, label: realms == 1 ? 'realm' : 'realms'),
              _Count(value: towns, label: towns == 1 ? 'town' : 'towns'),
              if (history.wars.isNotEmpty) _Count(value: wars, label: wars == 1 ? 'war' : 'wars'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '$value', style: AtlasText.body(p.ink, size: 12).copyWith(fontWeight: FontWeight.w600)),
        TextSpan(text: ' $label', style: AtlasText.body(p.softInk, size: 12)),
      ]),
    );
  }
}
