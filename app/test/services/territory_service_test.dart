import 'package:flutter_test/flutter_test.dart';
import 'package:app/services/territory_service.dart';

import '../support/tiny_world.dart';

void main() {
  final world = tinyWorld();
  const service = TerritoryService();

  int owner(int x, int y, int year) => service.ownerAt(world.history, world.width, x, y, year);

  test('nobody owns anything before the realm exists', () {
    expect(owner(1, 0, 0), -1);
  });

  test('the capital is owned as soon as the realm has any reach', () {
    expect(owner(1, 0, 50), 0);
  });

  test('the realm grows to cover a farther cell', () {
    expect(owner(1, 1, 50), -1);
    expect(owner(1, 1, 100), 0);
  });

  test('cells out of reach are never owned', () {
    expect(owner(0, 0, 300), -1);
    expect(owner(0, 1, 300), -1);
  });

  test('ownersAt lists every cell row by row', () {
    expect(service.ownersAt(world, 200).toList(), [-1, 0, -1, 0]);
  });
}
