from worldsmith.models.biome_map import BiomeMap
from worldsmith.models.rainfall_map import RainfallMap
from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.models.terrain_type import Terrain
from worldsmith.services.biome_classifier import classify_land_biome, classify_water_biome


def generate_biomes(
    terrain: TerrainMap, temps: TemperatureMap, rain: RainfallMap
) -> BiomeMap:
    """Give every cell a biome from its terrain, temperature and rainfall."""
    biomes = BiomeMap(terrain.width, terrain.height)
    for y in range(terrain.height):
        for x in range(terrain.width):
            celsius = temps.get(x, y)
            if terrain.is_land(x, y):
                biome = classify_land_biome(celsius, rain.get(x, y))
            else:
                is_deep = terrain.classify(x, y) == Terrain.DEEP_OCEAN
                biome = classify_water_biome(celsius, is_deep)
            biomes.set(x, y, biome)
    return biomes
