from worldsmith.models.grid import Grid
from worldsmith.services.smoothing import box_blur


def test_constant_grid_is_unchanged():
    g = Grid(6, 4, fill=5.0)
    box_blur(g, passes=3)
    assert all(abs(v - 5.0) < 1e-9 for row in g.data for v in row)


def test_spike_spreads_out():
    g = Grid(5, 5)
    g.set(2, 2, 9.0)
    box_blur(g)
    assert g.get(2, 2) < 9.0 and g.get(1, 2) > 0 and g.get(2, 1) > 0


def test_blur_wraps_east_west():
    g = Grid(5, 3)
    g.set(0, 1, 9.0)
    box_blur(g)
    assert g.get(4, 1) > 0  # the far edge felt the spike


def test_zero_passes_does_nothing():
    g = Grid(3, 3)
    g.set(1, 1, 4.0)
    box_blur(g, passes=0)
    assert g.get(1, 1) == 4.0 and g.get(0, 0) == 0.0
