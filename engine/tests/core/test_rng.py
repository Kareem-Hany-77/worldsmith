from worldsmith.core.rng import WorldRNG


def test_same_seed_same_numbers():
    a, b = WorldRNG("abc"), WorldRNG("abc")
    assert [a.random() for _ in range(5)] == [b.random() for _ in range(5)]


def test_different_seed_different_numbers():
    assert WorldRNG("abc").random() != WorldRNG("xyz").random()


def test_children_are_independent_and_deterministic():
    a, b = WorldRNG(42), WorldRNG(42)
    assert a.child("terrain").random() == b.child("terrain").random()
    assert a.child("terrain").random() != a.child("civs").random()
