from collections import deque
from dataclasses import dataclass
from enum import Enum

from worldsmith.heightmap import Heightmap


class Terrain(Enum):
    DEEP_OCEAN = "deep_ocean"
    OCEAN = "ocean"
    BEACH = "beach"
    LOWLAND = "lowland"
    HIGHLAND = "highland"
    MOUNTAIN = "mountain"


@dataclass
class Landmass:
    """A connected region of land cells."""

    cells: list
    is_continent: bool

    @property
    def size(self) -> int:
        return len(self.cells)


def sea_level_for_land_fraction(hm: Heightmap, land_fraction: float) -> float:
    """Pick the elevation where `land_fraction` of the map ends up above water."""
    if not 0.0 <= land_fraction <= 1.0:
        raise ValueError("land_fraction must be between 0 and 1")
    values = sorted(v for row in hm.data for v in row)
    index = int((1.0 - land_fraction) * (len(values) - 1))
    return values[index]


class TerrainMap:
    """A heightmap plus a sea level: tells you what every cell is."""

    DEEP_RATIO = 0.5  # water below half of the sea level counts as deep
    BEACH_BAND = 0.04  # share of land height that is beach
    LOWLAND_BAND = 0.45
    HIGHLAND_BAND = 0.75
    CONTINENT_SHARE = 0.02  # a landmass this big (of all cells) is a continent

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
        land = sum(1 for y in range(self.height) for x in range(self.width) if self.is_land(x, y))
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

    def landmasses(self) -> list:
        """Find connected land regions (4-neighbour flood fill), biggest first."""
        seen = [[False] * self.width for _ in range(self.height)]
        found = []
        min_continent = max(1, int(self.width * self.height * self.CONTINENT_SHARE))
        for sy in range(self.height):
            for sx in range(self.width):
                if seen[sy][sx] or not self.is_land(sx, sy):
                    continue
                cells = []
                queue = deque([(sx, sy)])
                seen[sy][sx] = True
                while queue:
                    x, y = queue.popleft()
                    cells.append((x, y))
                    for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                        if (
                            0 <= nx < self.width
                            and 0 <= ny < self.height
                            and not seen[ny][nx]
                            and self.is_land(nx, ny)
                        ):
                            seen[ny][nx] = True
                            queue.append((nx, ny))
                found.append(Landmass(cells, len(cells) >= min_continent))
        found.sort(key=lambda m: m.size, reverse=True)
        return found


def build_terrain(heightmap: Heightmap, land_fraction: float = 0.35) -> TerrainMap:
    return TerrainMap(heightmap, sea_level_for_land_fraction(heightmap, land_fraction))
