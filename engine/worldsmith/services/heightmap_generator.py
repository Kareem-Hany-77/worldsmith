from worldsmith.core.rng import WorldRNG
from worldsmith.models.heightmap import Heightmap
from worldsmith.services.noise import ValueNoise2D, fractal_noise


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
