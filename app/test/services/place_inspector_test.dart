import 'package:app/models/cell_position.dart';
import 'package:app/services/place_inspector.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tiny_world.dart';

void main() {
  final world = tinyWorld();
  const inspector = PlaceInspector();

  test('a land cell reports biome, height and gauges', () {
    final info = inspector.inspect(world, const CellPosition(1, 0));
    expect(info.title, 'Temperate Forest');
    expect(info.kind, 'Land');
    expect(info.gauges.length, 3);
    expect(info.gauges.last.label, 'Elevation');
    expect(info.gauges.last.valueText, '3,120 m');
    expect(info.blurb, isNotEmpty);
  });

  test('a water cell reports depth', () {
    final info = inspector.inspect(world, const CellPosition(0, 0));
    expect(info.kind, 'Water');
    expect(info.gauges.last.label, 'Depth');
  });

  test('formats thousands', () {
    expect(formatThousands(5), '5');
    expect(formatThousands(1200), '1,200');
    expect(formatThousands(1234567), '1,234,567');
  });

  test('without a year there is no owner line', () {
    final info = inspector.inspect(world, const CellPosition(1, 0));
    expect(info.ownerName, isNull);
  });

  test('with a year, land says who rules it', () {
    final ruled = inspector.inspect(world, const CellPosition(1, 0), year: 200);
    expect(ruled.ownerName, 'Testland');
    expect(ruled.ownerRgb, 0xA63D2F);
  });

  test('land out of reach is unclaimed and the sea has no owner', () {
    final early = inspector.inspect(world, const CellPosition(1, 1), year: 50);
    expect(early.ownerName, 'Unclaimed');
    expect(early.ownerRgb, isNull);
    final sea = inspector.inspect(world, const CellPosition(0, 0), year: 200);
    expect(sea.ownerName, isNull);
  });
}
