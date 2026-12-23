from worldsmith.models.heightmap import Heightmap
from worldsmith.models.terrain_type import Terrain


class TerrainMap:
    """A heightmap plus a sea level: tells you what every cell is."""

    DEEP_RATIO = 0.5  # water below half of the sea level counts as deep
    BEACH_BAND = 0.04  # share of land height that is beach
    LOWLAND_BAND = 0.45
    HIGHLAND_BAND = 0.75

    def __init__(self, heightmap: Heightmap, sea_level: float):
        self.heightmap = heightmap
        self.sea_level = sea_level

    @property
    def width(self) -> int:
        return self.heightmap.width

    @property
    def height(self) -> int:
        return self.heightmap.height

    def is_land(self, x: int, y: int) -> bool:
        return self.heightmap.get(x, y) > self.sea_level

    def land_fraction(self) -> float:
        land = sum(
            1 for y in range(self.height) for x in range(self.width) if self.is_land(x, y)
        )
        return land / (self.width * self.height)

    def classify(self, x: int, y: int) -> Terrain:
        v = self.heightmap.get(x, y)
        if v <= self.sea_level:
            if v < self.sea_level * self.DEEP_RATIO:
                return Terrain.DEEP_OCEAN
            return Terrain.OCEAN
        t = (v - self.sea_level) / (1.0 - self.sea_level)
        if t < self.BEACH_BAND:
            return Terrain.BEACH
        if t < self.LOWLAND_BAND:
            return Terrain.LOWLAND
        if t < self.HIGHLAND_BAND:
            return Terrain.HIGHLAND
        return Terrain.MOUNTAIN
