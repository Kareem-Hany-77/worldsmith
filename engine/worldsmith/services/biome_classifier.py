from worldsmith.models.biome_type import Biome

SEA_ICE_BELOW = -8.0  # sea this cold freezes over
ICE_CAP_BELOW = -20.0  # land this cold is glacier
TUNDRA_BELOW = -2.0
TAIGA_BELOW = 7.0
TEMPERATE_BELOW = 20.0

DESERT_BELOW = 250.0  # mm per year
STEPPE_BELOW = 600.0
FOREST_BELOW = 1400.0
SAVANNA_BELOW = 800.0
TROPICAL_FOREST_BELOW = 1800.0


def classify_water_biome(celsius: float, is_deep: bool) -> Biome:
    if celsius < SEA_ICE_BELOW:
        return Biome.SEA_ICE
    return Biome.DEEP_OCEAN if is_deep else Biome.OCEAN


def classify_land_biome(celsius: float, rain_mm: float) -> Biome:
    """A simple Whittaker-style table: temperature picks the band, rain picks the biome."""
    if celsius < ICE_CAP_BELOW:
        return Biome.ICE_CAP
    if celsius < TUNDRA_BELOW:
        return Biome.TUNDRA
    if celsius < TAIGA_BELOW:
        return Biome.TUNDRA if rain_mm < DESERT_BELOW else Biome.TAIGA
    if celsius < TEMPERATE_BELOW:
        if rain_mm < DESERT_BELOW:
            return Biome.DESERT
        if rain_mm < STEPPE_BELOW:
            return Biome.STEPPE
        if rain_mm < FOREST_BELOW:
            return Biome.TEMPERATE_FOREST
        return Biome.TEMPERATE_RAINFOREST
    if rain_mm < DESERT_BELOW:
        return Biome.DESERT
    if rain_mm < SAVANNA_BELOW:
        return Biome.SAVANNA
    if rain_mm < TROPICAL_FOREST_BELOW:
        return Biome.TROPICAL_FOREST
    return Biome.RAINFOREST
