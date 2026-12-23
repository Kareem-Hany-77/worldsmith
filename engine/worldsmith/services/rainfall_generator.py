import math

from worldsmith.models.rainfall_map import RainfallMap
from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.smoothing import box_blur
from worldsmith.services.temperature_generator import latitude
from worldsmith.services.wind import wind_direction

MAX_EVAPORATION = 0.35  # moisture a warm ocean cell adds to the air
OCEAN_RAIN = 0.02  # share of moisture that falls on open sea per cell
LAND_RAIN = 0.02  # share that falls on flat land per cell
LAND_EVAPORATION = 0.012  # moisture plants and soil give back to the air
OROGRAPHIC = 5.0  # extra rain when the wind climbs a slope
MM_PER_UNIT = 40000.0  # converts "moisture lost" into millimetres per year


def latitude_wetness(lat: float) -> float:
    """Wet at the equator and near 60 degrees, dry near 30 degrees and at the poles."""
    return 0.5 + 0.5 * math.cos(lat * math.pi * 3.0)


def generate_rainfall(
    terrain: TerrainMap,
    temps: TemperatureMap,
    max_rain: float = 3500.0,
    smoothing: int = 2,
) -> RainfallMap:
    """Simulate moisture carried by the wind across each row of the map.

    - Warm ocean fills the air with moisture.
    - Rain falls a little everywhere, a lot when the wind has to climb a slope.
    - Rain removes moisture, so the far side of mountains and the deep inland are dry.
    - Climate belts: the subtropics (~30 degrees) and poles get less rain.
    The map wraps around east-west, like a globe. A light blur removes row-by-row speckle.
    """
    width, height = terrain.width, terrain.height
    hm = terrain.heightmap
    rain_map = RainfallMap(width, height)

    for y in range(height):
        lat = latitude(y, height)
        direction = wind_direction(lat)
        wetness = 0.4 + 0.6 * latitude_wetness(lat)
        order = list(range(width)) if direction > 0 else list(range(width - 1, -1, -1))

        moisture = 0.5
        previous = hm.get(order[0], y)
        for lap in range(2):  # first lap warms the air up, second lap records rain
            for x in order:
                v = hm.get(x, y)
                if v <= terrain.sea_level:
                    warmth = min(1.0, max(0.05, (temps.get(x, y) + 5.0) / 35.0))
                    moisture = min(1.0, moisture + MAX_EVAPORATION * warmth)
                    share = OCEAN_RAIN
                else:
                    warmth = min(1.0, max(0.0, (temps.get(x, y) + 5.0) / 35.0))
                    moisture = min(1.0, moisture + LAND_EVAPORATION * warmth)
                    climb = max(0.0, v - previous)
                    share = min(1.0, LAND_RAIN + OROGRAPHIC * climb)
                rain = moisture * share * wetness
                moisture -= rain
                if lap == 1:
                    rain_map.set(x, y, min(max_rain, rain * MM_PER_UNIT))
                previous = v
    box_blur(rain_map, passes=smoothing)
    return rain_map
