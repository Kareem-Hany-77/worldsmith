from worldsmith.models.civilization import Civilization
from worldsmith.models.realm import Realm

COST_SCALE = 10  # travel cost in tenths
END_OF_TIME = 2000


def realm_to_dict(realm: Realm) -> dict:
    """One realm as JSON-friendly data.

    `cost` is the travel cost from the capital to each cell (value / scale),
    -1 where the realm can never reach. A cell belongs to a realm in a given year
    when its cost is within the realm's reach: power(year) * reach_max.
    """
    return {
        "id": realm.id,
        "name": realm.name,
        "color": realm.color,
        "capital": list(realm.capital),
        "founded": realm.founded,
        "rise": realm.rise,
        "plateau": realm.plateau,
        "decline": realm.decline,
        "fell": realm.fell,
        "reach_max": round(realm.reach_max, 2),
        "towns": [
            {"name": t.name, "x": t.x, "y": t.y, "founded": t.founded} for t in realm.towns
        ],
        "cost": {
            "scale": COST_SCALE,
            "data": [-1 if c is None else round(c * COST_SCALE) for c in realm.cost],
        },
    }


def civilization_to_dict(civ: Civilization) -> dict:
    return {
        "start_year": 0,
        "end_year": END_OF_TIME,
        "realms": [realm_to_dict(r) for r in civ.realms],
        "wars": [
            {
                "name": w.name,
                "attacker": w.attacker,
                "defender": w.defender,
                "start": w.start,
                "end": w.end,
                "winner": w.winner,
            }
            for w in civ.wars
        ],
        "languages": [
            {
                "realm": l.realm,
                "name": l.name,
                "parent": l.parent,
                "shifts": l.shifts,
                "words": l.words,
            }
            for l in civ.languages
        ],
        "wonders": [
            {"name": w.name, "realm": w.realm, "x": w.x, "y": w.y, "year": w.year}
            for w in civ.wonders
        ],
    }
