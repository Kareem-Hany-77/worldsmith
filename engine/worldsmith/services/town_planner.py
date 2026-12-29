from worldsmith.core.rng import WorldRNG
from worldsmith.models.habitability_map import HabitabilityMap
from worldsmith.models.realm import Realm, Town
from worldsmith.services.name_maker import NameMaker
from worldsmith.services.realm_planner import wrapped_distance

TOWNS_PER_REALM = 3
TOWN_SPACING = 5.0
END_OF_TIME = 2000
YEAR_STEP = 5


def year_reach_covers(realm: Realm, cost: float, last_year: int = END_OF_TIME):
    """The first year the realm's reach is at least `cost`, or None."""
    for year in range(realm.founded, last_year + 1, YEAR_STEP):
        if realm.reach_at(year) >= cost:
            return year
    return None


def plan_towns(realm: Realm, hab: HabitabilityMap, namer: NameMaker, rng: WorldRNG) -> list:
    """Up to three towns inside the realm: good land, spread out, founded as the realm grows."""
    w = hab.width
    candidates = []
    for i, cost in enumerate(realm.cost):
        if cost is None or not realm.reach_max * 0.15 <= cost <= realm.reach_max * 0.85:
            continue
        x, y = i % w, i // w
        score = hab.get(x, y) + rng.uniform(0.0, 0.15)
        candidates.append((-score, y, x))
    candidates.sort()

    placed = [realm.capital]
    towns = []
    for _, y, x in candidates:
        if len(towns) == TOWNS_PER_REALM:
            break
        if any(wrapped_distance((x, y), p, w) < TOWN_SPACING for p in placed):
            continue
        founded = year_reach_covers(realm, realm.cost[y * w + x])
        if founded is None:
            continue
        placed.append((x, y))
        towns.append(Town(namer.town_name(), x, y, founded))
    towns.sort(key=lambda t: (t.founded, t.name))
    return towns
