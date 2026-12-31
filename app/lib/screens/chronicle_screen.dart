import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/event_filter.dart';
import '../models/history_event.dart';
import '../services/atlas_text.dart';
import '../services/world_session.dart';
import '../widgets/chronicle_filter_bar.dart';
import '../widgets/event_card.dart';

/// Everything that happened in the world, oldest first, with filters.
class ChronicleScreen extends StatefulWidget {
  const ChronicleScreen({super.key, required this.session, required this.onSeeOnMap});

  final WorldSession session;
  final ValueChanged<HistoryEvent> onSeeOnMap;

  @override
  State<ChronicleScreen> createState() => _ChronicleScreenState();
}

class _ChronicleScreenState extends State<ChronicleScreen> {
  EventFilter _filter = EventFilter.all;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final world = widget.session.world;
        final p = context.palette;
        final shown = [
          for (final e in widget.session.events)
            if (_filter.matches(e.kind)) e
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('THE AGES OF ${(world?.seed ?? '').toUpperCase()}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AtlasText.label(p.softInk)),
                  const SizedBox(height: 2),
                  Text('Chronicle', style: AtlasText.display(p.ink, size: 32)),
                ],
              ),
            ),
            ChronicleFilterBar(filter: _filter, onPick: (f) => setState(() => _filter = f)),
            const SizedBox(height: 6),
            Expanded(child: _list(context, shown)),
          ],
        );
      },
    );
  }

  Widget _list(BuildContext context, List<HistoryEvent> events) {
    final p = context.palette;
    if (events.isEmpty) {
      return Center(child: Text('No events of this kind yet.', style: AtlasText.italic(p.softInk)));
    }
    final history = widget.session.world?.history;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final e = events[i];
            final realm = history?.realmById(e.realmId);
            return EventCard(
              event: e,
              accent: realm?.color ?? p.leafGold,
              onSeeOnMap: () => widget.onSeeOnMap(e),
            );
          },
        ),
      ),
    );
  }
}
