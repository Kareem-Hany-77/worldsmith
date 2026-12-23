from worldsmith.models.heightmap import Heightmap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.models.terrain_type import Terrain


def make_map(rows):
    hm = Heightmap(len(rows[0]), len(rows))
    for y, row in enumerate(rows):
        for x, v in enumerate(row):
            hm.set(x, y, v)
    return hm


def test_classify_bands():
    world = TerrainMap(make_map([[0.1, 0.4, 0.505, 0.7, 0.8, 1.0]]), 0.5)
    assert world.classify(0, 0) == Terrain.DEEP_OCEAN
    assert world.classify(1, 0) == Terrain.OCEAN
    assert world.classify(2, 0) == Terrain.BEACH
    assert world.classify(3, 0) == Terrain.LOWLAND
    assert world.classify(4, 0) == Terrain.HIGHLAND
    assert world.classify(5, 0) == Terrain.MOUNTAIN


def test_land_fraction_and_is_land():
    world = TerrainMap(make_map([[0.0, 1.0], [1.0, 1.0]]), 0.5)
    assert world.is_land(1, 0) and not world.is_land(0, 0)
    assert world.land_fraction() == 0.75
