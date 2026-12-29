from worldsmith.services.habitability_generator import generate_habitability, touches_water
from worldsmith.services.world_generator import generate_world

W, H = 48, 24


def make():
    return generate_world("hab", W, H, land_fraction=0.4)


def test_water_is_uninhabitable():
    w = make()
    for y in range(H):
        for x in range(W):
            if not w.terrain.is_land(x, y):
                assert generate_habitability(w.terrain, w.biomes).get(x, y) == 0


def test_scores_stay_between_zero_and_one_and_land_has_some():
    w = make()
    hab = generate_habitability(w.terrain, w.biomes)
    assert 0 <= hab.min() and hab.max() <= 1
    assert hab.max() > 0.5


def test_touches_water_finds_a_coast():
    w = make()
    coasts = sum(touches_water(w.terrain, x, y) for y in range(H) for x in range(W) if w.terrain.is_land(x, y))
    assert coasts > 0
