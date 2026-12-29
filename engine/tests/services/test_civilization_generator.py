from worldsmith.services.world_generator import generate_world


def make(seed="civ"):
    return generate_world(seed, 64, 32, land_fraction=0.4).civilizations


def test_same_seed_same_realms():
    a, b = make(), make()
    assert [(r.name, r.capital, r.founded, r.reach_max) for r in a.realms] == [
        (r.name, r.capital, r.founded, r.reach_max) for r in b.realms
    ]
    assert a.owners_at(1000) == b.owners_at(1000)


def test_different_seeds_make_different_realms():
    assert [r.name for r in make("one").realms] != [r.name for r in make("two").realms]


def test_there_are_realms_and_each_has_a_reach():
    civ = make()
    assert len(civ.realms) >= 3
    assert all(r.reach_max > 0 for r in civ.realms)


def test_nothing_is_owned_before_the_first_founding_and_land_fills_up_later():
    civ = make()
    first = min(r.founded for r in civ.realms)
    assert all(o == -1 for o in civ.owners_at(first - 1 if first > 0 else -1))
    assert sum(o >= 0 for o in civ.owners_at(1500)) > sum(o >= 0 for o in civ.owners_at(first + 20))


def test_owners_are_always_real_realms():
    civ = make()
    ids = {r.id for r in civ.realms}
    for year in (0, 300, 900, 1700):
        assert set(civ.owners_at(year)) <= ids | {-1}
