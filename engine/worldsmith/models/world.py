from dataclasses import dataclass

from worldsmith.models.biome_map import BiomeMap
from worldsmith.models.civilization import Civilization
from worldsmith.models.heightmap import Heightmap
from worldsmith.models.rainfall_map import RainfallMap
from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap


@dataclass
class World:
    """Everything generated so far for one seed."""

    seed: str
    heightmap: Heightmap
    terrain: TerrainMap
    temperature: TemperatureMap
    rainfall: RainfallMap
    biomes: BiomeMap
    civilizations: Civilization
