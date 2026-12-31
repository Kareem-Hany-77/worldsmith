import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/history_event.dart';
import '../services/atlas_text.dart';
import 'event_kind_tag.dart';

/// One entry of the chronicle, with a button that jumps to it on the map.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.accent, required this.onSeeOnMap});

  final HistoryEvent event;

  /// The colour of the realm the event belongs to.
  final Color accent;
  final VoidCallback onSeeOnMap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(5)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('YEAR ${event.year}', style: AtlasText.label(p.softInk, size: 10.5)),
                        const Spacer(),
                        EventKindTag(text: event.kind.group),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(event.title, style: AtlasText.display(p.ink, size: 16)),
                    const SizedBox(height: 4),
                    Text(event.body, style: AtlasText.italic(p.softInk, size: 12.5)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: onSeeOnMap,
                        icon: Icon(Icons.place_outlined, size: 16, color: p.gold),
                        label: Text('SEE ON THE MAP', style: AtlasText.display(p.gold, size: 10.5, spacing: 1.4)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
