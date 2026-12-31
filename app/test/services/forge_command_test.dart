import 'dart:math';

import 'package:app/models/forge_settings.dart';
import 'package:app/models/map_size.dart';
import 'package:app/services/forge_command.dart';
import 'package:app/services/seed_roller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const command = ForgeCommand();

  test('builds the export command from the settings', () {
    const s = ForgeSettings(seed: 'ember-482', landPercent: 40, size: MapSize.large);
    expect(command.build(s), 'python main.py export ember-482 0.40 --size large');
  });

  test('a seed with spaces is quoted and an empty one uses the default', () {
    expect(command.build(const ForgeSettings(seed: 'my world')), contains('"my world"'));
    expect(command.build(const ForgeSettings(seed: '  ')), contains('export worldsmith '));
  });

  test('rolled seeds look like word-number', () {
    final seed = const SeedRoller().roll(Random(1));
    expect(RegExp(r'^[a-z]+-\d{3}$').hasMatch(seed), isTrue);
  });
}
