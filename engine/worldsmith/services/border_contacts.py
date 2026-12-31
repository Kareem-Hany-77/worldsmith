from bisect import bisect_right

from worldsmith.models.civilization import Civilization

STEP = 10


class _Coverage:
    """Each realm's reachable cells sorted by cost, so the cells within a given
    reach are a prefix of the list."""

    def __init__(self, civ: Civilization):
        self.civ = civ
        self.cells = []
        self.costs = []
        for r in civ.realms:
            pairs = sorted((c, i) for i, c in enumerate(r.cost) if c is not None)
            self.costs.append([c for c, _ in pairs])
            self.cells.append([i for _, i in pairs])

    def owners(self, year: int) -> dict:
        """Cell index -> owner id for every owned cell. Same rule as
        Civilization.owner_at: smallest cost/reach wins, ties to the lower id."""
        best = {}
        for r in self.civ.realms:
            reach = r.reach_at(year)
            if reach <= 0:
                continue
            n = bisect_right(self.costs[r.id], reach)
            for k in range(n):
                score = self.costs[r.id][k] / reach
                i = self.cells[r.id][k]
                if i not in best or score < best[i][0]:
                    best[i] = (score, r.id)
        return {i: v[1] for i, v in best.items()}


def touching_pairs(civ: Civilization, year: int, coverage=None) -> set:
    """Pairs (a, b), a < b, of realms that own neighbouring cells in `year`."""
    coverage = coverage or _Coverage(civ)
    owners = coverage.owners(year)
    w = civ.width
    pairs = set()
    for i, a in owners.items():
        x, y = i % w, i // w
        for j in (y * w + (x + 1) % w, (y + 1) * w + x):
            b = owners.get(j)
            if b is not None and b != a:
                pairs.add((min(a, b), max(a, b)))
    return pairs


def first_contacts(civ: Civilization, end_year: int) -> dict:
    """The first year (on a ten-year grid) each pair of realms touch."""
    coverage = _Coverage(civ)
    first = {}
    for year in range(0, end_year + 1, STEP):
        for pair in touching_pairs(civ, year, coverage):
            first.setdefault(pair, year)
    return first
