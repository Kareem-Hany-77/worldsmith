from worldsmith.models.biome_type import Biome
from worldsmith.services.biome_generator import generate_biomes
from worldsmith.services.world_generator import generate_world


def test_water_cells_get_water_biomes_and_land_cells_get_land_biomes():
    w = generate_world("hello", land_fraction=0.4)
    for y in range(w.terrain.height):
        for x in range(w.terrain.width):
            assert w.biomes.get(x, y).is_water == (not w.terrain.is_land(x, y))


def test_biomes_are_deterministic():
    w = generate_world("abc", 48, 24)
    again = generate_biomes(w.terrain, w.temperature, w.rainfall)
    assert again.data == w.biomes.data


def test_a_normal_world_has_variety():
    w = generate_world("hello", land_fraction=0.4)
    assert len(w.biomes.counts(land_only=True)) >= 6


def test_poles_are_cold_biomes_and_equator_is_not():
    w = generate_world("hello", land_fraction=0.4)
    cold = {Biome.ICE_CAP, Biome.TUNDRA, Biome.SEA_ICE, Biome.TAIGA}
    top = [w.biomes.get(x, 0) for x in range(w.biomes.width)]
    middle = [w.biomes.get(x, w.biomes.height // 2) for x in range(w.biomes.width)]
    assert sum(b in cold for b in top) > 0.8 * len(top)
    assert sum(b in cold for b in middle) < 0.2 * len(middle)
