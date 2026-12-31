import '../models/history_data.dart';
import '../models/history_event.dart';
import '../models/realm_info.dart';

/// Lists what happened in the world, oldest first, from the realms' own dates.
class EventBuilder {
  const EventBuilder();

  static const _foundedLines = [
    'Settlers gather round a new hearth and name their land {name}.',
    'A clan of farmers and herders raise the first walls of {name}.',
    'Wanderers settle at last, and the realm of {name} begins.',
  ];

  List<HistoryEvent> build(HistoryData history) {
    final events = <HistoryEvent>[];
    for (final r in history.realms) {
      events.add(HistoryEvent(
        year: r.founded,
        kind: EventKind.realmFounded,
        title: '${r.name} is founded',
        body: _foundedLines[r.id % _foundedLines.length].replaceAll('{name}', r.name),
        realmId: r.id,
        x: r.capitalX,
        y: r.capitalY,
      ));
      events.add(HistoryEvent(
        year: r.founded + r.rise,
        kind: EventKind.realmPeak,
        title: '${r.name} reaches its height',
        body: 'The borders of ${r.name} have never been wider, and its capital is the envy of its neighbours.',
        realmId: r.id,
        x: r.capitalX,
        y: r.capitalY,
      ));
      final fell = r.fell;
      if (fell != null && fell <= history.endYear) {
        events.add(HistoryEvent(
          year: fell,
          kind: EventKind.realmFell,
          title: '${r.name} falls',
          body: 'The last of its provinces slip away, and the banners of ${r.name} come down.',
          realmId: r.id,
          x: r.capitalX,
          y: r.capitalY,
        ));
      }
      events.addAll(_townEvents(r));
    }
    events.sort((a, b) {
      final c = a.year.compareTo(b.year);
      return c != 0 ? c : a.realmId.compareTo(b.realmId);
    });
    return events;
  }

  Iterable<HistoryEvent> _townEvents(RealmInfo r) sync* {
    for (final t in r.towns) {
      yield HistoryEvent(
        year: t.founded,
        kind: EventKind.townFounded,
        title: '${t.name} is founded in ${r.name}',
        body: 'A new town rises as ${r.name} spreads across the land.',
        realmId: r.id,
        x: t.x,
        y: t.y,
      );
    }
  }

  /// The most recent event on or before [year], or null if none yet.
  HistoryEvent? latestAt(List<HistoryEvent> events, int year) {
    HistoryEvent? latest;
    for (final e in events) {
      if (e.year > year) break;
      latest = e;
    }
    return latest;
  }
}
