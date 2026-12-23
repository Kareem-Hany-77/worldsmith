from worldsmith.models.heightmap import Heightmap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.heightmap_generator import generate_heightmap
from worldsmith.services.temperature_generator import generate_temperature, latitude
from worldsmith.services.terrain_builder import build_terrain


def flat_world(width=20, height=20, elevation=0.6, sea=0.5):
    return TerrainMap(Heightmap(width, height, fill=elevation), sea)


def row_mean(temps, y):
    return sum(temps.get(x, y) for x in range(temps.width)) / temps.width


def test_latitude_is_zero_at_equator_and_one_at_poles():
    assert latitude(0, 100) > 0.98
    assert latitude(99, 100) > 0.98
    assert latitude(50, 100) < 0.02


def test_equator_is_warmer_than_poles():
    temps = generate_temperature(flat_world(), "seed")
    assert row_mean(temps, 10) > row_mean(temps, 0) + 30
    assert row_mean(temps, 10) > row_mean(temps, 19) + 30


def test_mountains_are_colder_than_lowlands():
    hm = Heightmap(20, 20, fill=0.55)
    hm.set(10, 10, 1.0)
    temps = generate_temperature(TerrainMap(hm, 0.5), "seed", wobble=0.0)
    assert temps.get(10, 10) < temps.get(9, 10) - 20


def test_ocean_has_no_altitude_cooling():
    hm = Heightmap(10, 10, fill=0.2)
    temps = generate_temperature(TerrainMap(hm, 0.5), "seed", wobble=0.0)
    assert temps.get(0, 5) > 25


def test_temperature_is_deterministic():
    terrain = build_terrain(generate_heightmap("abc", 32, 16))
    a = generate_temperature(terrain, "abc")
    b = generate_temperature(terrain, "abc")
    assert a.data == b.data


def test_wobble_stays_small():
    flat = flat_world()
    calm = generate_temperature(flat, "x", wobble=0.0)
    noisy = generate_temperature(flat, "x", wobble=3.0)
    for y in range(flat.height):
        for x in range(flat.width):
            assert abs(calm.get(x, y) - noisy.get(x, y)) <= 3.0
