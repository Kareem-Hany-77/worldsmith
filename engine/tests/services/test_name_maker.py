from worldsmith.core.rng import WorldRNG
from worldsmith.services.name_maker import NameMaker


def test_same_seed_same_names():
    a, b = NameMaker(WorldRNG("x")), NameMaker(WorldRNG("x"))
    assert [a.realm_name() for _ in range(5)] == [b.realm_name() for _ in range(5)]


def test_names_never_repeat():
    m = NameMaker(WorldRNG("y"))
    names = [m.realm_name() for _ in range(60)] + [m.town_name() for _ in range(60)]
    assert len(set(names)) == len(names)


def test_names_start_with_a_capital():
    m = NameMaker(WorldRNG("z"))
    assert all(m.realm_name()[0].isupper() for _ in range(20))
