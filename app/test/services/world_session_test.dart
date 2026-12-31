import 'package:app/services/world_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tiny_world.dart';

void main() {
  test('opening a world sets its timeline, events and revision', () {
    final session = WorldSession(startYear: 100);
    var calls = 0;
    session.addListener(() => calls++);
    session.open(tinyWorld());
    expect(session.revision, 1);
    expect(session.timeline.maxYear, 400);
    expect(session.timeline.year, 100);
    expect(session.events, isNotEmpty);
    expect(calls, 1);
    session.open(tinyWorld());
    expect(session.revision, 2);
    session.dispose();
  });

  test('text that is not a world throws and changes nothing', () {
    final session = WorldSession();
    expect(() => session.openText('not json'), throwsA(anything));
    expect(session.world, isNull);
    session.dispose();
  });
}
