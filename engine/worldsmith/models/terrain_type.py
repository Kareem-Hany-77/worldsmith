from enum import Enum


class Terrain(Enum):
    DEEP_OCEAN = "deep_ocean"
    OCEAN = "ocean"
    BEACH = "beach"
    LOWLAND = "lowland"
    HIGHLAND = "highland"
    MOUNTAIN = "mountain"

    @property
    def is_water(self) -> bool:
        return self in (Terrain.DEEP_OCEAN, Terrain.OCEAN)

    @property
    def label(self) -> str:
        return self.value.replace("_", " ").title()
