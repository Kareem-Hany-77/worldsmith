import 'package:app/models/history_data.dart';
import 'package:app/models/history_event.dart';
import 'package:app/models/cell_position.dart';
import 'package:app/services/event_builder.dart';
import 'package:app/services/place_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tiny_world.dart';

Map<String, dynamic> _realm(int id, String name, int founded) => {
      'id': id, 'name': name, 'color': '#a63d2f', 'capital': [0, 0],
      'founded': founded, 'rise': 100, 'plateau': 100, 'decline': null, 'fell': null,
      'reach_max': 2.0, 'towns': [], 'cost': {'scale': 10, 'data': [0]},
    };

void main() {
  final history = HistoryData.fromJson({
    'start_year': 0,
    'end_year': 1000,
    'realms': [_realm(0, 'Aleun', 0), _realm(1, 'Karmiar', 200)],
    'languages': [
      {'realm': 0, 'name': 'Aleunese', 'parent': null, 'shifts': [], 'words': {'sun': 'nonshef'}},
      {'realm': 1, 'name': 'Karmiaran', 'parent': 0, 'shifts': ['k > ch', 'o > u'], 'words': {'sun': 'nunshif'}},
    ],
  });

  test('languages are read, and a missing list means none', () {
    expect(history.languages.length, 2);
    expect(history.languageOf(1)!.parent, 0);
    expect(history.languageOf(1)!.shifts, ['k > ch', 'o > u']);
    expect(history.languageOf(5), isNull);
    expect(tinyWorld().history.languages, isEmpty);
  });

  test('each language gives an event in its realm founding year', () {
    final events = const EventBuilder()
        .build(history)
        .where((e) => e.kind == EventKind.languageBorn)
        .toList();
    expect(events.map((e) => e.year).toList(), [0, 200]);
    expect(events.first.title, 'Aleunese is first spoken');
    expect(events.last.title, 'Karmiaran grows out of Aleunese');
    expect(events.last.body, contains('k > ch, o > u'));
  });

  test('a tapped place says which tongue is spoken there', () {
    final info = const PlaceInspector().inspect(tinyWorld(withLanguage: true), const CellPosition(1, 0), year: 200);
    expect(info.languageName, 'Testic');
    expect(info.languageWord, 'sun = sol');
  });

  test('no language line without a language, or for the sea', () {
    final plain = const PlaceInspector().inspect(tinyWorld(), const CellPosition(1, 0), year: 200);
    expect(plain.languageName, isNull);
    final sea = const PlaceInspector().inspect(tinyWorld(withLanguage: true), const CellPosition(0, 0), year: 200);
    expect(sea.languageName, isNull);
  });
}
