import 'package:flutter/material.dart';

import '../models/event_filter.dart';
import 'layer_chip.dart';

/// The row of kinds you can filter the chronicle by.
class ChronicleFilterBar extends StatelessWidget {
  const ChronicleFilterBar({super.key, required this.filter, required this.onPick});

  final EventFilter filter;
  final ValueChanged<EventFilter> onPick;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final f in EventFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: LayerChip(label: f.label, selected: f == filter, onTap: () => onPick(f)),
            ),
        ],
      ),
    );
  }
}
