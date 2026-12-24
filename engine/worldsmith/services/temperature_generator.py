import math

from worldsmith.core.rng import WorldRNG
from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.noise import ValueNoise2D, fractal_noise


def latitude(y: int, height: int) -> float:
    """0.0 at the equator (middle row), 1.0 at the poles (top and bottom rows)."""
    return abs((y + 0.5) / height - 0.5) * 2.0


def generate_temperature(
    terrain: TerrainMap,
    seed,
    equator_temp: float = 30.0,
    pole_temp: float = -20.0,
    mountain_cooling: float = 28.0,
    wobble: float = 3.0,
) -> TemperatureMap:
    """Temperature in Celsius from latitude, altitude and a little noise.

    - Warmest at the equator, coldest at the poles.
    - Land cools down as it climbs (up to `mountain_cooling` at the highest peak).
    - A gentle noise wobble (+/- `wobble`) keeps climate bands from being ruler-straight.
    """
    noise = ValueNoise2D(WorldRNG(seed).child("temperature"))
    width, height = terrain.width, terrain.height
    temps = TemperatureMap(width, height)
    for y in range(height):
        lat = latitude(y, height)
        base = pole_temp + (equator_temp - pole_temp) * math.cos(lat * math.pi / 2)
        for x in range(width):
            temp = base
            v = terrain.heightmap.get(x, y)
            if v > terrain.sea_level:
                altitude = (v - terrain.sea_level) / (1.0 - terrain.sea_level)
                temp -= mountain_cooling * altitude
            n = fractal_noise(noise, x / width * 6.0, y / height * 6.0, octaves=3)
            temp += (n - 0.5) * 2.0 * wobble
            temps.set(x, y, temp)
    return temps
