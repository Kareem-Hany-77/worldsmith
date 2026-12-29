import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/history_event.dart';
import '../services/atlas_text.dart';
import '../services/timeline_controller.dart';
import 'play_button.dart';
import 'timeline_slider.dart';

/// Play, pause and scrub through the years, with the latest event beneath.
class TimelineCard extends StatelessWidget {
  const TimelineCard({super.key, required this.timeline, required this.latest});

  final TimelineController timeline;
  final HistoryEvent? latest;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          PlayButton(playing: timeline.playing, onTap: timeline.togglePlay),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text('YEAR', style: AtlasText.label(p.softInk, size: 10)),
                    const Spacer(),
                    Text('${timeline.minYear}', style: AtlasText.body(p.softInk, size: 11)),
                    Text('  \u2014  ', style: AtlasText.body(p.softInk, size: 11)),
                    Text('${timeline.maxYear}', style: AtlasText.body(p.softInk, size: 11)),
                  ],
                ),
                TimelineSlider(
                  year: timeline.year,
                  minYear: timeline.minYear,
                  maxYear: timeline.maxYear,
                  onStart: timeline.pause,
                  onChanged: timeline.setYear,
                ),
                Text(
                  latest == null ? 'The world is still quiet.' : 'Year ${latest!.year}: ${latest!.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtlasText.italic(p.softInk, size: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
