import 'package:app/models/event_filter.dart';
import 'package:app/models/forge_settings.dart';
import 'package:app/models/history_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('All matches everything', () {
    for (final k in EventKind.values) {
      expect(EventFilter.all.matches(k), isTrue);
    }
  });

  test('Realm covers founding and height, Fall and Town match their own', () {
    expect(EventFilter.realm.matches(EventKind.realmFounded), isTrue);
    expect(EventFilter.realm.matches(EventKind.realmPeak), isTrue);
    expect(EventFilter.realm.matches(EventKind.realmFell), isFalse);
    expect(EventFilter.fall.matches(EventKind.realmFell), isTrue);
    expect(EventFilter.town.matches(EventKind.townFounded), isTrue);
  });

  test('land share is kept between 15 and 60', () {
    const s = ForgeSettings();
    expect(s.copyWith(landPercent: 90).landPercent, 60);
    expect(s.copyWith(landPercent: 3).landPercent, 15);
  });
}
