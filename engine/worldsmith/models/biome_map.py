from collections import Counter

from worldsmith.models.biome_type import Biome


class BiomeMap:
    """A biome for every cell, indexed as data[y][x]."""

    def __init__(self, width: int, height: int, fill: Biome = Biome.OCEAN):
        if width <= 0 or height <= 0:
            raise ValueError("width and height must be positive")
        self.width = width
        self.height = height
        self.data = [[fill] * width for _ in range(height)]

    def get(self, x: int, y: int) -> Biome:
        return self.data[y][x]

    def set(self, x: int, y: int, biome: Biome) -> None:
        self.data[y][x] = biome

    def counts(self, land_only: bool = False) -> Counter:
        """How many cells each biome covers, optionally skipping water."""
        counter = Counter(b for row in self.data for b in row)
        if land_only:
            return Counter({b: n for b, n in counter.items() if not b.is_water})
        return counter
