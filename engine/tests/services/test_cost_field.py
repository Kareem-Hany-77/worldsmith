from worldsmith.models.heightmap import Heightmap
from worldsmith.models.habitability_map import HabitabilityMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.cost_field import compute_costs

# 5x3: a land strip in the middle row, water above and below, with a gap of water at x=3.
def make():
    hm = Heightmap(5, 3, fill=0.0)
    for x in range(5):
        hm.set(x, 1, 0.52)
    hm.set(3, 1, 0.0)
    terrain = TerrainMap(hm, 0.5)
    hab = HabitabilityMap(5, 3)
    for x in range(5):
        hab.set(x, 1, 0.75)  # step cost 1 / (0.25 + 0.75) = 1 (the cells are low, no extra)
    return terrain, hab


def test_cost_grows_along_the_land():
    terrain, hab = make()
    costs = compute_costs(terrain, hab, (0, 1))
    assert costs[1 * 5 + 0] == 0
    assert costs[1 * 5 + 1] > 0
    assert costs[1 * 5 + 2] > costs[1 * 5 + 1]


def test_water_is_never_reached():
    terrain, hab = make()
    costs = compute_costs(terrain, hab, (0, 1))
    assert costs[0] is None  # the sea above
    assert costs[1 * 5 + 3] is None


def test_the_world_wraps_so_the_far_side_is_reached_the_short_way():
    terrain, hab = make()
    costs = compute_costs(terrain, hab, (0, 1))
    # (4,1) is one step west of (0,1) around the edge, so it is cheap
    assert costs[1 * 5 + 4] is not None
    assert costs[1 * 5 + 4] < costs[1 * 5 + 2]
