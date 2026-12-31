from worldsmith.core.rng import WorldRNG
from worldsmith.models.civilization import Civilization
from worldsmith.models.wonder import Wonder

WONDER_CHANCE = 0.7
WONDER_NAMES = [
    "The Glass Lighthouse", "The Great Library", "The Sun Terraces", "The Singing Bridge",
    "The Iron Colossus", "The Hanging Orchards", "The Star Observatory", "The Marble Aqueduct",
    "The Silent Archive", "The Tidal Gate", "The Lantern Spire", "The Salt Cathedral",
]


def plan_wonders(civ: Civilization, rng: WorldRNG, end_year: int) -> list:
    """Some realms raise one great building around the time of their height,
    never after they have fallen. Names are never used twice."""
    wonders = []
    free = list(WONDER_NAMES)
    for realm in civ.realms:
        r = rng.child(f"wonder-{realm.id}")
        if r.random() > WONDER_CHANCE or not free:
            continue
        year = realm.founded + realm.rise + r.randint(0, max(0, realm.plateau // 2))
        if year > end_year or (realm.fell is not None and year >= realm.fell):
            continue
        sites = [(realm.capital[0], realm.capital[1])]
        sites += [(t.x, t.y) for t in realm.towns if t.founded <= year]
        x, y = r.choice(sites)
        name = free.pop(r.randint(0, len(free) - 1))
        wonders.append(Wonder(name, realm.id, x, y, year))
    wonders.sort(key=lambda w: (w.year, w.realm))
    return wonders
