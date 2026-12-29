from worldsmith.services.town_planner import TOWNS_PER_REALM, year_reach_covers
from worldsmith.services.world_generator import generate_world


def make():
    return generate_world("towns", 64, 32, land_fraction=0.4)


def test_towns_are_inside_the_realm_and_appear_when_its_reach_gets_there():
    civ = make().civilizations
    w = civ.width
    for realm in civ.realms:
        assert len(realm.towns) <= TOWNS_PER_REALM
        for t in realm.towns:
            cost = realm.cost[t.y * w + t.x]
            assert cost is not None
            assert realm.reach_at(t.founded) >= cost
            assert t.founded >= realm.founded


def test_year_reach_covers_is_none_for_a_cost_that_is_too_far():
    realm = make().civilizations.realms[0]
    assert year_reach_covers(realm, realm.reach_max * 5) is None


def test_a_realm_owns_its_capital_while_it_lives():
    civ = make().civilizations
    realm = civ.realms[0]
    x, y = realm.capital
    year = realm.founded + realm.rise
    assert civ.owner_at(x, y, year) == realm.id
