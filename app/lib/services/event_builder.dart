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
    events.addAll(_warEvents(history));
    events.addAll(_wonderEvents(history));
    events.addAll(_languageEvents(history));
    events.sort((a, b) {
      final c = a.year.compareTo(b.year);
      return c != 0 ? c : a.realmId.compareTo(b.realmId);
    });
    return events;
  }

  Iterable<HistoryEvent> _warEvents(HistoryData history) sync* {
    for (final w in history.wars) {
      final attacker = history.realmById(w.attacker);
      final defender = history.realmById(w.defender);
      if (attacker == null || defender == null) continue;
      yield HistoryEvent(
        year: w.start,
        kind: EventKind.warStarted,
        title: '${w.name} begins',
        body: '${attacker.name} marches on ${defender.name}, and the border villages empty.',
        realmId: w.attacker,
        x: defender.capitalX,
        y: defender.capitalY,
      );
      if (w.end > history.endYear) continue;
      final winner = w.winner == null ? null : history.realmById(w.winner!);
      yield HistoryEvent(
        year: w.end,
        kind: EventKind.warEnded,
        title: winner == null ? '${w.name} ends in stalemate' : '${winner.name} wins ${w.name}',
        body: winner == null
            ? 'Neither ${attacker.name} nor ${defender.name} can break the other, and the armies go home.'
            : 'After ${w.end - w.start} years of fighting, the peace is ${winner.name}\'s to give.',
        realmId: w.winner ?? w.defender,
        x: defender.capitalX,
        y: defender.capitalY,
      );
    }
  }

  Iterable<HistoryEvent> _languageEvents(HistoryData history) sync* {
    for (final l in history.languages) {
      final realm = history.realmById(l.realm);
      if (realm == null) continue;
      final parent = l.parent == null ? null : history.languageOf(l.parent!);
      yield HistoryEvent(
        year: realm.founded,
        kind: EventKind.languageBorn,
        title: parent == null ? '${l.name} is first spoken' : '${l.name} grows out of ${parent.name}',
        body: parent == null
            ? 'The people of ${realm.name} speak a tongue no one else shares.'
            : 'Ages of distance change the sounds (${l.shifts.join(', ')}), and a new tongue is born.',
        realmId: l.realm,
        x: realm.capitalX,
        y: realm.capitalY,
      );
    }
  }

  Iterable<HistoryEvent> _wonderEvents(HistoryData history) sync* {
    for (final w in history.wonders) {
      final realm = history.realmById(w.realm);
      if (realm == null) continue;
      yield HistoryEvent(
        year: w.year,
        kind: EventKind.wonderBuilt,
        title: '${w.name} is raised',
        body: 'The builders of ${realm.name} finish a marvel that travellers will cross the world to see.',
        realmId: w.realm,
        x: w.x,
        y: w.y,
      );
    }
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
