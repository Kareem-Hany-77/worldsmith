from worldsmith.models.heightmap import Heightmap
from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.heightmap_generator import generate_heightmap
from worldsmith.services.rainfall_generator import generate_rainfall, latitude_wetness
from worldsmith.services.temperature_generator import generate_temperature
from worldsmith.services.terrain_builder import build_terrain

SEA = 0.5


def strip_world(width=60, height=60, ridge=False):
    """Land on the west, ocean on the east (x >= 50). Wind at the equator blows west."""
    hm = Heightmap(width, height, fill=0.52)
    for y in range(height):
        for x in range(50, width):
            hm.set(x, y, 0.49)
        if ridge:
            for i, h in enumerate((0.7, 0.8, 0.9, 1.0)):  # climbing as the wind goes west
                hm.set(35 - i, y, h)
            for i, h in enumerate((0.9, 0.8, 0.7)):
                hm.set(30 - i, y, h)
    return TerrainMap(hm, SEA), TemperatureMap(width, height, fill=20.0)


def simulate(terrain, temps):
    return generate_rainfall(terrain, temps, max_rain=1e9, smoothing=0)


def mean_row(rain, y, x0, x1):
    return sum(rain.get(x, y) for x in range(x0, x1)) / (x1 - x0)


def test_wetness_pattern():
    assert latitude_wetness(0.0) > 0.99
    assert latitude_wetness(1.0 / 3.0) < 0.01
    assert latitude_wetness(2.0 / 3.0) > 0.99


def test_rain_is_never_negative_or_above_max():
    terrain = build_terrain(generate_heightmap("abc", 64, 32))
    rain = generate_rainfall(terrain, generate_temperature(terrain, "abc"), max_rain=2000.0)
    assert 0.0 <= rain.min() and rain.max() <= 2000.0


def test_same_input_same_rainfall():
    terrain = build_terrain(generate_heightmap("abc", 64, 32))
    temps = generate_temperature(terrain, "abc")
    assert generate_rainfall(terrain, temps).data == generate_rainfall(terrain, temps).data


def test_coast_is_wetter_than_deep_inland():
    terrain, temps = strip_world()
    rain = simulate(terrain, temps)
    assert mean_row(rain, 30, 44, 50) > 2 * mean_row(rain, 30, 2, 8)


def test_mountains_cast_a_rain_shadow():
    terrain, temps = strip_world(ridge=True)
    rain = simulate(terrain, temps)
    windward_slope = mean_row(rain, 30, 32, 36)
    leeward = mean_row(rain, 30, 18, 26)
    assert windward_slope > 2 * leeward


def test_equator_is_wetter_than_subtropics():
    terrain, temps = strip_world()
    rain = simulate(terrain, temps)
    assert mean_row(rain, 30, 40, 50) > 1.5 * mean_row(rain, 39, 40, 50)
