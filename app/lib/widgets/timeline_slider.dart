import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';

/// A gold slider over the years. Touching it pauses playback.
class TimelineSlider extends StatelessWidget {
  const TimelineSlider({
    super.key,
    required this.year,
    required this.minYear,
    required this.maxYear,
    required this.onChanged,
    required this.onStart,
    this.step = 5,
  });

  final int year;
  final int minYear;
  final int maxYear;
  final int step;
  final ValueChanged<int> onChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 4,
        activeTrackColor: p.leafGold,
        inactiveTrackColor: p.track,
        thumbColor: p.leafGold,
        overlayColor: p.leafGold.withValues(alpha: 0.18),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        trackShape: const RoundedRectSliderTrackShape(),
      ),
      child: Slider(
        value: year.clamp(minYear, maxYear).toDouble(),
        min: minYear.toDouble(),
        max: maxYear.toDouble(),
        divisions: ((maxYear - minYear) / step).round(),
        onChangeStart: (_) => onStart(),
        onChanged: (v) => onChanged(v.round()),
      ),
    );
  }
}
