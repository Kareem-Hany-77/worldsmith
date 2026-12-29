from worldsmith.models.biome_map import BiomeMap
from worldsmith.models.biome_type import Biome
from worldsmith.models.habitability_map import HabitabilityMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.models.terrain_type import Terrain

BIOME_SCORE = {
    Biome.TEMPERATE_FOREST: 1.00,
    Biome.STEPPE: 0.90,
    Biome.TEMPERATE_RAINFOREST: 0.80,
    Biome.SAVANNA: 0.70,
    Biome.TROPICAL_FOREST: 0.60,
    Biome.RAINFOREST: 0.45,
    Biome.TAIGA: 0.35,
    Biome.DESERT: 0.15,
    Biome.TUNDRA: 0.12,
    Biome.ICE_CAP: 0.0,
}

TERRAIN_FACTOR = {
    Terrain.BEACH: 0.9,
    Terrain.LOWLAND: 1.0,
    Terrain.HIGHLAND: 0.75,
    Terrain.MOUNTAIN: 0.3,
}

COAST_BONUS = 0.12  # fresh fish, trade and harbours


def touches_water(terrain: TerrainMap, x: int, y: int) -> bool:
    """True if any of the 8 neighbours is water (the east and west edges wrap)."""
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            ny = y + dy
            if (dx or dy) and 0 <= ny < terrain.height:
                if not terrain.is_land((x + dx) % terrain.width, ny):
                    return True
    return False


def generate_habitability(terrain: TerrainMap, biomes: BiomeMap) -> HabitabilityMap:
    """Score every land cell by biome, steepness and nearness to the coast."""
    hab = HabitabilityMap(terrain.width, terrain.height)
    for y in range(terrain.height):
        for x in range(terrain.width):
            if not terrain.is_land(x, y):
                continue
            score = BIOME_SCORE.get(biomes.get(x, y), 0.0)
            score *= TERRAIN_FACTOR[terrain.classify(x, y)]
            if score > 0 and touches_water(terrain, x, y):
                score += COAST_BONUS
            hab.set(x, y, min(1.0, score))
    return hab
