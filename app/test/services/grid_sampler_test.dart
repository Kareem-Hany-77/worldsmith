import 'package:app/services/grid_sampler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tiny_world.dart';

void main() {
  final world = tinyWorld();
  final sampler = GridSampler(world);

  test('the middle of four cells is their average', () {
    expect(sampler.sample(world.elevation, 1.0, 1.0), closeTo(0.45, 1e-9));
  });

  test('a cell centre returns that cell exactly', () {
    expect(sampler.sample(world.elevation, 1.5, 0.5), closeTo(0.8, 1e-9));
  });

  test('the world wraps east to west', () {
    expect(sampler.sample(world.elevation, 0.0, 0.5), closeTo(0.45, 1e-9));
  });

  test('nearest biome prefers the wanted kind', () {
    expect(sampler.nearestBiome(1.0, 0.5, wantWater: false).isWater, isFalse);
    expect(sampler.nearestBiome(1.0, 0.5, wantWater: true).isWater, isTrue);
  });
}
