import pytest

from worldsmith.heightmap import Heightmap, generate_heightmap
from worldsmith.terrain import Terrain, TerrainMap, build_terrain, sea_level_for_land_fraction


def make_map(rows):
    hm = Heightmap(len(rows[0]), len(rows))
    for y, row in enumerate(rows):
        for x, v in enumerate(row):
            hm.set(x, y, v)
    return hm


def test_sea_level_hits_target_land_fraction():
    hm = generate_heightmap("abc", 64, 32)
    for target in (0.2, 0.35, 0.6):
        world = TerrainMap(hm, sea_level_for_land_fraction(hm, target))
        assert abs(world.land_fraction() - target) < 0.02


def test_invalid_land_fraction():
    with pytest.raises(ValueError):
        sea_level_for_land_fraction(Heightmap(2, 2), 1.5)


def test_more_land_means_lower_sea_level():
    hm = generate_heightmap("abc", 64, 32)
    assert sea_level_for_land_fraction(hm, 0.6) < sea_level_for_land_fraction(hm, 0.2)


def test_classify_bands():
    hm = make_map([[0.1, 0.4, 0.505, 0.7, 0.8, 1.0]])
    world = TerrainMap(hm, 0.5)
    assert world.classify(0, 0) == Terrain.DEEP_OCEAN
    assert world.classify(1, 0) == Terrain.OCEAN
    assert world.classify(2, 0) == Terrain.BEACH
    assert world.classify(3, 0) == Terrain.LOWLAND
    assert world.classify(4, 0) == Terrain.HIGHLAND
    assert world.classify(5, 0) == Terrain.MOUNTAIN


def test_landmasses_are_found_and_sorted():
    hm = make_map(
        [
            [1, 1, 0, 0, 0, 0],
            [1, 1, 0, 0, 1, 0],
            [0, 0, 0, 0, 0, 0],
            [0, 1, 1, 1, 0, 0],
        ]
    )
    masses = TerrainMap(hm, 0.5).landmasses()
    assert [m.size for m in masses] == [4, 3, 1]


def test_diagonal_cells_are_not_connected():
    hm = make_map([[1, 0], [0, 1]])
    assert len(TerrainMap(hm, 0.5).landmasses()) == 2


def test_continent_vs_island():
    hm = make_map([[1] * 5 + [0] * 5] * 10)
    hm.set(9, 9, 1)
    masses = TerrainMap(hm, 0.5).landmasses()
    assert masses[0].is_continent and not masses[-1].is_continent


def test_build_terrain_is_deterministic():
    a = build_terrain(generate_heightmap("abc"), 0.4)
    b = build_terrain(generate_heightmap("abc"), 0.4)
    assert a.sea_level == b.sea_level
