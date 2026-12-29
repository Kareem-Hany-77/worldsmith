from worldsmith.core.rng import WorldRNG

STARTS = [
    "Al", "Ber", "Kar", "Sol", "Bran", "Ys", "Ven", "Mor", "Tal", "Dun",
    "Ael", "Vey", "Os", "Ur", "Hal", "Nor", "Cor", "Ish", "Zan", "Fen",
]
MIDDLES = ["", "", "der", "a", "e", "o", "ra", "la", "ve", "mi", "tha", "ni"]
REALM_ENDS = ["moor", "a", "un", "mere", "och", "mir", "ia", "and", "heim", "on", "ar", "is", "wick", "gar"]
TOWN_ENDS = ["ford", "haven", "port", "holm", "by", "stead", "wick", "gate", "ton", "field"]


class NameMaker:
    """Makes made-up names, never the same one twice."""

    def __init__(self, rng: WorldRNG):
        self._rng = rng
        self._taken = set()

    def _make(self, ends: list) -> str:
        for _ in range(200):
            name = self._rng.choice(STARTS) + self._rng.choice(MIDDLES) + self._rng.choice(ends)
            if name not in self._taken:
                self._taken.add(name)
                return name
        # Out of fresh combinations (only happens in tiny tests): number it.
        n = 2
        while f"{name} {n}" in self._taken:
            n += 1
        name = f"{name} {n}"
        self._taken.add(name)
        return name

    def realm_name(self) -> str:
        return self._make(REALM_ENDS)

    def town_name(self) -> str:
        return self._make(TOWN_ENDS)
