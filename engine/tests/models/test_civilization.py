from worldsmith.models.civilization import Civilization
from worldsmith.models.realm import Realm

# A 3x1 world. Realm 0 reaches cells 0 and 1, realm 1 reaches cells 1 and 2.
def make():
    a = Realm(0, "A", "#000000", (0, 0), 0, 10, 100, None, reach_max=10.0, cost=[0.0, 4.0, None])
    b = Realm(1, "B", "#000000", (2, 0), 0, 10, 100, None, reach_max=10.0, cost=[None, 6.0, 0.0])
    return Civilization(3, 1, [a, b])


def test_nobody_owns_anything_before_founding():
    assert make().owners_at(-5) == [-1, -1, -1]


def test_cells_belong_to_the_realm_they_are_closest_to():
    assert make().owners_at(50) == [0, 0, 1]  # the shared middle cell is nearer to A


def test_an_unreachable_cell_stays_free():
    assert make().owner_at(2, 0, 50) == 1
    civ = make()
    civ.realms[1].cost[2] = None
    assert civ.owner_at(2, 0, 50) == -1


def test_a_young_realm_owns_only_its_capital_area():
    civ = make()
    assert civ.owner_at(0, 0, 1) == 0
    assert civ.owner_at(1, 0, 1) == -1  # reach is still too short for cost 4
