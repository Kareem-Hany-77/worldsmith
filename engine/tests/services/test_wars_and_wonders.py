from worldsmith.services.border_contacts import _Coverage, first_contacts, touching_pairs
from worldsmith.services.war_planner import plan_wars
from worldsmith.services.wonder_planner import WONDER_NAMES, plan_wonders
from worldsmith.services.world_generator import generate_world
from worldsmith.core.rng import WorldRNG


def make(seed="war"):
    return generate_world(seed, 96, 48, land_fraction=0.4).civilizations


def test_fast_coverage_matches_the_ownership_rule():
    civ = make()
    cov = _Coverage(civ)
    for year in (100, 700, 1500):
        slow = {i: o for i, o in enumerate(civ.owners_at(year)) if o >= 0}
        assert cov.owners(year) == slow


def test_contacts_are_pairs_in_order_and_only_when_both_exist():
    civ = make()
    for (a, b), year in first_contacts(civ, 2000).items():
        assert a < b
        assert civ.realms[a].power_at(year) > 0 and civ.realms[b].power_at(year) > 0
    assert touching_pairs(civ, -1) == set()


def test_wars_are_between_living_neighbours_and_well_formed():
    civ = make()
    assert civ.wars
    contacts = first_contacts(civ, 2000)
    for w in civ.wars:
        assert 0 <= w.start < w.end <= 2000
        assert w.attacker != w.defender
        assert (min(w.attacker, w.defender), max(w.attacker, w.defender)) in contacts
        assert civ.realms[w.attacker].power_at(w.start) > 0
        assert civ.realms[w.defender].power_at(w.start) > 0
        assert w.winner in (None, w.attacker, w.defender)
    assert [w.start for w in civ.wars] == sorted(w.start for w in civ.wars)


def test_war_names_are_unique():
    civ = make()
    names = [w.name for w in civ.wars]
    assert len(names) == len(set(names))


def test_same_seed_same_wars_and_wonders():
    a, b = make(), make()
    assert a.wars == b.wars
    assert a.wonders == b.wonders
    assert plan_wars(a, WorldRNG("x"), 2000) == plan_wars(a, WorldRNG("x"), 2000)


def test_wonders_are_unique_built_in_time_and_on_a_realm_site():
    civ = make()
    assert civ.wonders
    names = [w.name for w in civ.wonders]
    assert len(names) == len(set(names)) and set(names) <= set(WONDER_NAMES)
    for w in civ.wonders:
        realm = civ.realms[w.realm]
        assert realm.founded + realm.rise <= w.year
        assert realm.fell is None or w.year < realm.fell
        sites = [realm.capital] + [(t.x, t.y) for t in realm.towns]
        assert (w.x, w.y) in sites


def test_realm_ownership_is_not_changed_by_wars():
    civ = make()
    before = civ.owners_at(900)
    plan_wonders(civ, WorldRNG("y"), 2000)
    assert civ.owners_at(900) == before
