from worldsmith.core.rng import WorldRNG
from worldsmith.services.habitability_generator import generate_habitability
from worldsmith.services.realm_planner import (
    choose_capitals,
    plan_realms,
    realm_count,
    wrapped_distance,
)
from worldsmith.services.world_generator import generate_world

W, H = 64, 32


def setup():
    w = generate_world("plan", W, H, land_fraction=0.4)
    return w, generate_habitability(w.terrain, w.biomes)


def test_realm_count_scales_with_land_and_is_limited():
    assert realm_count(0) == 3
    assert realm_count(1500) == 5
    assert realm_count(100000) == 9


def test_wrapped_distance_goes_the_short_way_round():
    assert wrapped_distance((0, 0), (63, 0), 64) == 1
    assert wrapped_distance((0, 0), (3, 4), 64) == 5


def test_capitals_are_on_land_and_spread_out():
    w, hab = setup()
    caps = choose_capitals(w.terrain, hab, 5)
    assert 1 <= len(caps) <= 5
    assert all(w.terrain.is_land(x, y) for x, y in caps)
    for i, a in enumerate(caps):
        for b in caps[i + 1:]:
            assert wrapped_distance(a, b, W) >= 3


def test_realms_are_founded_in_order_with_unique_names_and_a_survivor():
    w, hab = setup()
    land = sum(1 for y in range(H) for x in range(W) if w.terrain.is_land(x, y))
    realms = plan_realms(w.terrain, hab, WorldRNG("plan").child("civilizations"), land)
    years = [r.founded for r in realms]
    assert years == sorted(years)
    assert len({r.name for r in realms}) == len(realms)
    assert any(r.decline is None for r in realms)
    assert [r.id for r in realms] == list(range(len(realms)))
