from worldsmith.core.rng import WorldRNG
from worldsmith.models.biome_map import BiomeMap
from worldsmith.models.civilization import Civilization
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.cost_field import compute_costs
from worldsmith.services.habitability_generator import generate_habitability
from worldsmith.services.name_maker import NameMaker
from worldsmith.services.language_planner import plan_languages
from worldsmith.services.realm_planner import plan_realms
from worldsmith.services.town_planner import plan_towns
from worldsmith.services.war_planner import plan_wars
from worldsmith.services.wonder_planner import plan_wonders

END_OF_TIME = 2000
PEAK_SHARE_MIN, PEAK_SHARE_MAX = 0.12, 0.24  # share of all land a realm holds at its peak


def generate_civilizations(terrain: TerrainMap, biomes: BiomeMap, seed) -> Civilization:
    """Plan the realms, work out how far each can reach, and place their towns."""
    rng = WorldRNG(seed).child("civilizations")
    hab = generate_habitability(terrain, biomes)
    land_cells = sum(
        1 for y in range(terrain.height) for x in range(terrain.width) if terrain.is_land(x, y)
    )
    realms = plan_realms(terrain, hab, rng, land_cells)
    town_namer = NameMaker(rng.child("towns"))

    for realm in realms:
        costs = compute_costs(terrain, hab, realm.capital)
        reachable = sorted(c for c in costs if c is not None)
        share = rng.uniform(PEAK_SHARE_MIN, PEAK_SHARE_MAX)
        k = min(len(reachable) - 1, max(1, int(share * land_cells)))
        realm.reach_max = reachable[k]
        # Beyond its peak reach a realm can never own a cell, so drop those costs.
        realm.cost = [c if c is not None and c <= realm.reach_max else None for c in costs]
        realm.towns = plan_towns(realm, hab, town_namer, rng)
    civ = Civilization(terrain.width, terrain.height, realms)
    civ.wars = plan_wars(civ, rng.child("wars"), END_OF_TIME)
    civ.wonders = plan_wonders(civ, rng.child("wonders"), END_OF_TIME)
    civ.languages = plan_languages(civ, rng.child("languages"))
    return civ
