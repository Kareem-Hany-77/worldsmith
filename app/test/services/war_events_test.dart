import 'package:app/models/event_filter.dart';
import 'package:app/models/history_data.dart';
import 'package:app/models/history_event.dart';
import 'package:app/services/event_builder.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _realm(int id, String name, int x) => {
      'id': id, 'name': name, 'color': '#a63d2f', 'capital': [x, 0],
      'founded': 0, 'rise': 100, 'plateau': 100, 'decline': null, 'fell': null,
      'reach_max': 2.0, 'towns': [], 'cost': {'scale': 10, 'data': [0, 0]},
    };

HistoryData _history({bool withWars = true}) => HistoryData.fromJson({
      'start_year': 0,
      'end_year': 1000,
      'realms': [_realm(0, 'Aleun', 0), _realm(1, 'Berun', 1)],
      if (withWars) ...{
        'wars': [
          {'name': 'The Salt War', 'attacker': 0, 'defender': 1, 'start': 300, 'end': 310, 'winner': 1},
          {'name': 'The Long War', 'attacker': 1, 'defender': 0, 'start': 900, 'end': 1200, 'winner': null},
        ],
        'wonders': [
          {'name': 'The Glass Lighthouse', 'realm': 0, 'x': 0, 'y': 0, 'year': 250},
        ],
      },
    });

void main() {
  const builder = EventBuilder();

  test('wars and wonders are read from the history', () {
    final h = _history();
    expect(h.wars.length, 2);
    expect(h.wars.first.winner, 1);
    expect(h.wars.last.winner, isNull);
    expect(h.wonders.single.name, 'The Glass Lighthouse');
    expect(h.warCountAt(305), 1);
    expect(h.warCountAt(310), 0);
  });

  test('a history without wars still loads', () {
    final h = _history(withWars: false);
    expect(h.wars, isEmpty);
    expect(h.wonders, isEmpty);
  });

  test('wars give a start and an end event, and wonders their own', () {
    final events = builder.build(_history());
    final kinds = events.map((e) => e.kind).toSet();
    expect(kinds, containsAll([EventKind.warStarted, EventKind.warEnded, EventKind.wonderBuilt]));
    final ended = events.firstWhere((e) => e.kind == EventKind.warEnded);
    expect(ended.title, 'Berun wins The Salt War');
    expect(ended.year, 310);
  });

  test('a war that outlasts the timeline has no end event', () {
    final events = builder.build(_history());
    expect(events.where((e) => e.kind == EventKind.warEnded).length, 1);
    expect(events.where((e) => e.kind == EventKind.warStarted).length, 2);
  });

  test('events stay in year order and the filters pick them out', () {
    final events = builder.build(_history());
    final years = events.map((e) => e.year).toList();
    expect(years, [...years]..sort());
    expect(events.where((e) => EventFilter.war.matches(e.kind)).length, 3);
    expect(events.where((e) => EventFilter.wonder.matches(e.kind)).length, 1);
  });
}
