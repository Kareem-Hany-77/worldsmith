from dataclasses import dataclass
from typing import Optional


@dataclass
class War:
    """A war between two neighbouring realms. It changes no borders; it is
    part of the story. `winner` is a realm id, or None for a stalemate."""

    name: str
    attacker: int
    defender: int
    start: int
    end: int
    winner: Optional[int]
