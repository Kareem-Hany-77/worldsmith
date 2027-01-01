from dataclasses import dataclass, field


@dataclass
class Civilization:
    """All realms of one world, and who owns which cell in any year."""

    width: int
    height: int
    realms: list
    wars: list = field(default_factory=list)
    wonders: list = field(default_factory=list)
    languages: list = field(default_factory=list)

    def owner_at(self, x: int, y: int, year: float) -> int:
        """Id of the realm that owns cell (x, y) in `year`, or -1 for nobody.

        Among realms whose reach covers the cell, the one for which the cell is
        closest to the centre of its reach wins. Ties go to the lower id.
        """
        i = y * self.width + x
        best_id, best_score = -1, None
        for r in self.realms:
            reach = r.reach_at(year)
            if reach <= 0:
                continue
            d = r.cost[i]
            if d is None or d > reach:
                continue
            score = d / reach
            if best_score is None or score < best_score:
                best_id, best_score = r.id, score
        return best_id

    def owners_at(self, year: float) -> list:
        """The owner of every cell in `year`, row by row."""
        return [self.owner_at(x, y, year) for y in range(self.height) for x in range(self.width)]

    def realm_by_id(self, realm_id: int):
        return self.realms[realm_id]
