import '../models/history_data.dart';
import '../models/history_event.dart';

/// Lists what happened in the world, oldest first, from the realms' own dates.
class EventBuilder {
  const EventBuilder();

  List<HistoryEvent> build(HistoryData history) {
    final events = <HistoryEvent>[];
    for (final r in history.realms) {
      events.add(HistoryEvent(
        year: r.founded,
        kind: EventKind.realmFounded,
        title: '${r.name} is founded',
        realmId: r.id,
      ));
      events.add(HistoryEvent(
        year: r.founded + r.rise,
        kind: EventKind.realmPeak,
        title: '${r.name} reaches its height',
        realmId: r.id,
      ));
      final fell = r.fell;
      if (fell != null && fell <= history.endYear) {
        events.add(HistoryEvent(
          year: fell,
          kind: EventKind.realmFell,
          title: '${r.name} falls',
          realmId: r.id,
        ));
      }
      for (final t in r.towns) {
        events.add(HistoryEvent(
          year: t.founded,
          kind: EventKind.townFounded,
          title: '${t.name} is founded in ${r.name}',
          realmId: r.id,
        ));
      }
    }
    events.sort((a, b) {
      final c = a.year.compareTo(b.year);
      return c != 0 ? c : a.realmId.compareTo(b.realmId);
    });
    return events;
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
