import math

from worldsmith.core.rng import WorldRNG
from worldsmith.models.habitability_map import HabitabilityMap
from worldsmith.models.realm import Realm
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.name_maker import NameMaker

REALM_COLORS = [
    "#a63d2f", "#2f6f8f", "#b9852b", "#4d7a3a", "#7a4a8f",
    "#c0663a", "#3d7a74", "#8f3a5a", "#5a5a9a", "#7a7a30",
]
MIN_REALMS, MAX_REALMS = 3, 9
CELLS_PER_EXTRA_REALM = 600
SETTLE_RADIUS = 3  # a capital wants good land all around it


def realm_count(land_cells: int) -> int:
    return max(MIN_REALMS, min(MAX_REALMS, MIN_REALMS + land_cells // CELLS_PER_EXTRA_REALM))


def wrapped_distance(a: tuple, b: tuple, width: int) -> float:
    dx = abs(a[0] - b[0])
    dx = min(dx, width - dx)
    return math.hypot(dx, a[1] - b[1])


def settlement_scores(terrain: TerrainMap, hab: HabitabilityMap) -> dict:
    """For each land cell, the habitability around it (a window, wrapping east-west)."""
    w, h = terrain.width, terrain.height
    scores = {}
    for y in range(h):
        for x in range(w):
            if not terrain.is_land(x, y):
                continue
            total = 0.0
            for dy in range(-SETTLE_RADIUS, SETTLE_RADIUS + 1):
                ny = y + dy
                if 0 <= ny < h:
                    for dx in range(-SETTLE_RADIUS, SETTLE_RADIUS + 1):
                        total += hab.get((x + dx) % w, ny)
            scores[(x, y)] = total
    return scores


def choose_capitals(terrain: TerrainMap, hab: HabitabilityMap, count: int) -> list:
    """Best settlement spots first, each kept well away from the ones already chosen."""
    scores = settlement_scores(terrain, hab)
    ranked = sorted(scores, key=lambda c: (-scores[c], c[1], c[0]))
    min_dist = max(6.0, math.sqrt(len(ranked) / count) * 1.1)
    while True:
        chosen = []
        for cell in ranked:
            if scores[cell] <= 0:
                break
            if all(wrapped_distance(cell, c, terrain.width) >= min_dist for c in chosen):
                chosen.append(cell)
                if len(chosen) == count:
                    return chosen
        if min_dist <= 3:
            return chosen
        min_dist -= 1


def plan_realms(terrain: TerrainMap, hab: HabitabilityMap, rng: WorldRNG, land_cells: int) -> list:
    """Pick capitals and give each realm a name, a founding year and a life story.

    The best land is settled first; the others follow at random gaps.
    """
    namer = NameMaker(rng.child("names"))
    capitals = choose_capitals(terrain, hab, realm_count(land_cells))
    realms = []
    year = rng.randint(0, 60)
    for i, capital in enumerate(capitals):
        decline = rng.randint(150, 400) if rng.random() < 0.6 else None
        realms.append(
            Realm(
                id=i,
                name=namer.realm_name(),
                color=REALM_COLORS[i % len(REALM_COLORS)],
                capital=capital,
                founded=year,
                rise=rng.randint(120, 320),
                plateau=rng.randint(150, 450),
                decline=decline,
            )
        )
        year += rng.randint(40, 320)
    if realms and all(r.decline is not None for r in realms):
        realms[-1].decline = None  # somebody always survives
    return realms
