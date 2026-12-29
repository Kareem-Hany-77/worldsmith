from dataclasses import dataclass, field
from typing import Optional


def smoothstep(t: float) -> float:
    """0 at t=0, 1 at t=1, gentle at both ends."""
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


@dataclass
class Town:
    name: str
    x: int
    y: int
    founded: int  # the year the realm's reach first covers it


@dataclass
class Realm:
    """A realm: founded at a capital, grows, holds, and may fall.

    Its power runs from 0 to 1 and back. At any year the realm owns every land
    cell whose travel cost from the capital is within its reach, which is its
    power times `reach_max`.
    """

    id: int
    name: str
    color: str
    capital: tuple
    founded: int
    rise: int
    plateau: int
    decline: Optional[int]  # None: the realm survives to the end of time
    reach_max: float = 0.0
    cost: list = field(default_factory=list)  # flat y*width+x, None if beyond reach
    towns: list = field(default_factory=list)

    @property
    def fell(self) -> Optional[int]:
        if self.decline is None:
            return None
        return self.founded + self.rise + self.plateau + self.decline

    @property
    def peak_year(self) -> int:
        return self.founded + self.rise

    def power_at(self, year: float) -> float:
        t = year - self.founded
        if t <= 0:
            return 0.0
        if t < self.rise:
            return smoothstep(t / self.rise)
        t -= self.rise
        if t < self.plateau or self.decline is None:
            return 1.0
        return 1.0 - smoothstep((t - self.plateau) / self.decline)

    def reach_at(self, year: float) -> float:
        return self.power_at(year) * self.reach_max
