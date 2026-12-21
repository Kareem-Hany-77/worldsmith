from worldsmith.noise import ValueNoise2D, fractal_noise
from worldsmith.rng import WorldRNG


class Heightmap:
    """A 2D grid of elevation values, indexed as data[y][x]."""

    def __init__(self, width: int, height: int, fill: float = 0.0):
        if width <= 0 or height <= 0:
            raise ValueError("width and height must be positive")
        self.width = width
        self.height = height
        self.data = [[fill] * width for _ in range(height)]

    def get(self, x: int, y: int) -> float:
        return self.data[y][x]

    def set(self, x: int, y: int, value: float) -> None:
        self.data[y][x] = value

    def min(self) -> float:
        return min(min(row) for row in self.data)

    def max(self) -> float:
        return max(max(row) for row in self.data)

    def normalize(self) -> None:
        """Stretch values so the lowest is 0.0 and the highest is 1.0."""
        low, high = self.min(), self.max()
        span = high - low
        if span == 0:
            return
        self.data = [[(v - low) / span for v in row] for row in self.data]


def generate_heightmap(
    seed,
    width: int = 128,
    height: int = 64,
    scale: float = 4.0,
    octaves: int = 5,
) -> Heightmap:
    """Generate terrain elevation in [0, 1] from a seed."""
    rng = WorldRNG(seed).child("terrain")
    noise = ValueNoise2D(rng)
    hm = Heightmap(width, height)
    for y in range(height):
        for x in range(width):
            nx = x / width * scale
            ny = y / height * scale
            hm.set(x, y, fractal_noise(noise, nx, ny, octaves=octaves))
    hm.normalize()
    return hm
