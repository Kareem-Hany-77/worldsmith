from worldsmith.models.biome_type import Biome

BIOME_COLORS = {
    Biome.DEEP_OCEAN: (18, 48, 110),
    Biome.OCEAN: (35, 100, 170),
    Biome.SEA_ICE: (200, 225, 240),
    Biome.ICE_CAP: (245, 248, 252),
    Biome.TUNDRA: (170, 180, 160),
    Biome.TAIGA: (60, 110, 90),
    Biome.STEPPE: (190, 190, 110),
    Biome.TEMPERATE_FOREST: (60, 145, 70),
    Biome.TEMPERATE_RAINFOREST: (25, 110, 75),
    Biome.DESERT: (228, 200, 130),
    Biome.SAVANNA: (205, 170, 70),
    Biome.TROPICAL_FOREST: (95, 165, 40),
    Biome.RAINFOREST: (10, 100, 40),
}


def biome_color(biome: Biome):
    return BIOME_COLORS[biome]
