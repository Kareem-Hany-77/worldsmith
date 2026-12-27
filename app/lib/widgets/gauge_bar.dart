import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/gauge_reading.dart';
import '../services/atlas_text.dart';

/// A labelled bar that fills up to its reading.
class GaugeBar extends StatelessWidget {
  const GaugeBar({super.key, required this.reading});

  final GaugeReading reading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(reading.label, style: AtlasText.body(p.softInk, size: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 1),
        Text(reading.valueText, style: AtlasText.display(p.ink, size: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Container(
            height: 5,
            color: p.track,
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: reading.fraction),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              builder: (context, f, _) => FractionallySizedBox(
                widthFactor: f,
                child: Container(color: reading.color),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
