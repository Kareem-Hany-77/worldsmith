import 'package:flutter_test/flutter_test.dart';
import 'package:app/services/era_names.dart';

void main() {
  test('every 250 years starts a new age', () {
    expect(EraNames.of(0), 'Age of Hearths');
    expect(EraNames.of(249), 'Age of Hearths');
    expect(EraNames.of(250), 'Age of Rising Realms');
    expect(EraNames.of(1999), 'Age of Lanterns');
  });

  test('after the last age comes the present day', () {
    expect(EraNames.of(2000), 'Present Day');
  });
}
