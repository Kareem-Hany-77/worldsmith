from dataclasses import dataclass


@dataclass
class Landmass:
    """A connected region of land cells."""

    cells: list
    is_continent: bool

    @property
    def size(self) -> int:
        return len(self.cells)
