import hashlib
import random


class WorldRNG:
    """Deterministic RNG. Same seed -> same world, always.

    Each subsystem (terrain, civs, languages) takes its own child stream,
    so adding randomness in one place never changes another.
    """

    def __init__(self, seed):
        self.seed = str(seed)
        self._rng = random.Random(self._to_int(self.seed))

    @staticmethod
    def _to_int(value: str) -> int:
        digest = hashlib.sha256(value.encode("utf-8")).digest()
        return int.from_bytes(digest[:8], "big")

    def child(self, name: str) -> "WorldRNG":
        return WorldRNG(f"{self.seed}:{name}")

    def random(self) -> float:
        return self._rng.random()

    def uniform(self, a: float, b: float) -> float:
        return self._rng.uniform(a, b)

    def randint(self, a: int, b: int) -> int:
        return self._rng.randint(a, b)

    def choice(self, seq):
        return self._rng.choice(seq)

    def shuffle(self, seq) -> None:
        self._rng.shuffle(seq)
