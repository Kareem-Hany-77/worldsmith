from enum import Enum


class Biome(Enum):
    DEEP_OCEAN = "deep_ocean"
    OCEAN = "ocean"
    SEA_ICE = "sea_ice"
    ICE_CAP = "ice_cap"
    TUNDRA = "tundra"
    TAIGA = "taiga"
    STEPPE = "steppe"
    TEMPERATE_FOREST = "temperate_forest"
    TEMPERATE_RAINFOREST = "temperate_rainforest"
    DESERT = "desert"
    SAVANNA = "savanna"
    TROPICAL_FOREST = "tropical_forest"
    RAINFOREST = "rainforest"

    @property
    def is_water(self) -> bool:
        return self in (Biome.DEEP_OCEAN, Biome.OCEAN, Biome.SEA_ICE)

    @property
    def label(self) -> str:
        return self.value.replace("_", " ").title()
