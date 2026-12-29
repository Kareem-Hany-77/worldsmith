import 'package:app/models/history_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/services/event_builder.dart';

import '../support/tiny_world.dart';

void main() {
  const builder = EventBuilder();
  final history = tinyWorld().history;

  test('lists founding, height and towns in year order', () {
    final events = builder.build(history);
    expect(events.map((e) => e.year).toList(), [0, 60, 100]);
    expect(events.map((e) => e.kind).toList(),
        [EventKind.realmFounded, EventKind.townFounded, EventKind.realmPeak]);
    expect(events.first.title, 'Testland is founded');
  });

  test('a realm that never falls has no fall event', () {
    expect(builder.build(history).any((e) => e.kind == EventKind.realmFell), isFalse);
  });

  test('latestAt finds the newest event so far', () {
    final events = builder.build(history);
    expect(builder.latestAt(events, -1), isNull);
    expect(builder.latestAt(events, 80)!.kind, EventKind.townFounded);
    expect(builder.latestAt(events, 400)!.kind, EventKind.realmPeak);
  });
}
