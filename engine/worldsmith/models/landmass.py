from dataclasses import dataclass


@dataclass
class Landmass:
    """A connected region of land cells."""

    cells: list
    is_continent: bool

    @property
    def size(self) -> int:
        return len(self.cells)

    @property
    def center(self) -> tuple:
        """Average position of all cells, as (x, y)."""
        n = len(self.cells)
        return (sum(x for x, _ in self.cells) / n, sum(y for _, y in self.cells) / n)
