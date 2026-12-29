import 'package:app/models/history_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tiny_world.dart';

void main() {
  final realm = tinyWorld().history.realms.first;

  test('parses the realm from world.json', () {
    expect(realm.name, 'Testland');
    expect(realm.rgb, 0xA63D2F);
    expect(realm.capitalX, 1);
    expect(realm.capitalY, 0);
    expect(realm.decline, isNull);
    expect(realm.towns.single.name, 'Hearth');
    expect(realm.costScale, 10);
  });

  test('power rises, holds and never falls without a decline', () {
    expect(realm.powerAt(0), 0);
    expect(realm.powerAt(50), closeTo(0.5, 1e-9));
    expect(realm.powerAt(100), closeTo(1, 1e-9));
    expect(realm.powerAt(399), 1);
    expect(realm.reachAt(100), 2.0);
  });

  test('a realm with a decline fades to nothing', () {
    final fading = HistoryData.fromJson({
      'start_year': 0,
      'end_year': 1000,
      'realms': [
        {
          'id': 0, 'name': 'Fade', 'color': '#000000', 'capital': [0, 0],
          'founded': 0, 'rise': 100, 'plateau': 100, 'decline': 200, 'fell': 400,
          'reach_max': 1.0, 'towns': [], 'cost': {'scale': 1, 'data': [0]},
        }
      ],
    }).realms.first;
    expect(fading.powerAt(300), closeTo(0.5, 1e-9));
    expect(fading.aliveAt(399), isTrue);
    expect(fading.aliveAt(400), isFalse);
  });

  test('a world without history has an empty history', () {
    expect(HistoryData.fromJson(null).isEmpty, isTrue);
  });

  test('counts living realms and founded towns', () {
    final history = tinyWorld().history;
    expect(history.aliveAt(0), isEmpty);
    expect(history.aliveAt(10).length, 1);
    expect(history.townCountAt(50), 0);
    expect(history.townCountAt(60), 1);
  });
}
