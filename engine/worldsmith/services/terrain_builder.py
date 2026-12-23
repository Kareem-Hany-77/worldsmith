from worldsmith.models.heightmap import Heightmap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.sea_level import sea_level_for_land_fraction


def build_terrain(heightmap: Heightmap, land_fraction: float = 0.35) -> TerrainMap:
    return TerrainMap(heightmap, sea_level_for_land_fraction(heightmap, land_fraction))
