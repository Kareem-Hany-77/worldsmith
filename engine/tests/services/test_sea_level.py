import pytest

from worldsmith.models.heightmap import Heightmap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.heightmap_generator import generate_heightmap
from worldsmith.services.sea_level import sea_level_for_land_fraction
from worldsmith.services.terrain_builder import build_terrain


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


def test_build_terrain_is_deterministic():
    a = build_terrain(generate_heightmap("abc"), 0.4)
    b = build_terrain(generate_heightmap("abc"), 0.4)
    assert a.sea_level == b.sea_level
