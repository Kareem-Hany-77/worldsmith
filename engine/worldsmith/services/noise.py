import math

from worldsmith.core.rng import WorldRNG


class ValueNoise2D:
    """Smooth 2D value noise driven by a seeded RNG.

    Same seed -> same noise field. Returns values in [0, 1].
    """

    SIZE = 256

    def __init__(self, rng: WorldRNG):
        self._values = [rng.random() for _ in range(self.SIZE)]
        self._perm = list(range(self.SIZE))
        rng.shuffle(self._perm)

    def _lattice(self, ix: int, iy: int) -> float:
        mask = self.SIZE - 1
        return self._values[self._perm[(self._perm[ix & mask] + iy) & mask]]

    @staticmethod
    def _smooth(t: float) -> float:
        return t * t * (3 - 2 * t)

    @staticmethod
    def _lerp(a: float, b: float, t: float) -> float:
        return a + (b - a) * t

    def sample(self, x: float, y: float) -> float:
        x0, y0 = math.floor(x), math.floor(y)
        tx = self._smooth(x - x0)
        ty = self._smooth(y - y0)
        top = self._lerp(self._lattice(x0, y0), self._lattice(x0 + 1, y0), tx)
        bottom = self._lerp(
            self._lattice(x0, y0 + 1), self._lattice(x0 + 1, y0 + 1), tx
        )
        return self._lerp(top, bottom, ty)


def fractal_noise(
    noise: ValueNoise2D,
    x: float,
    y: float,
    octaves: int = 5,
    persistence: float = 0.5,
    lacunarity: float = 2.0,
) -> float:
    """Layer several noise octaves (fBm). Returns a value in [0, 1]."""
    total = 0.0
    amplitude = 1.0
    frequency = 1.0
    max_amplitude = 0.0
    for _ in range(octaves):
        total += noise.sample(x * frequency, y * frequency) * amplitude
        max_amplitude += amplitude
        amplitude *= persistence
        frequency *= lacunarity
    return total / max_amplitude
