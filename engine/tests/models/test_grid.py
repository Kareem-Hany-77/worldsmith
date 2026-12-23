import pytest

from worldsmith.models.grid import Grid


def test_dimensions_and_fill():
    g = Grid(4, 3, fill=0.5)
    assert (g.width, g.height) == (4, 3)
    assert g.get(3, 2) == 0.5


def test_invalid_size():
    with pytest.raises(ValueError):
        Grid(0, 5)


def test_set_get_and_bounds():
    g = Grid(3, 2)
    g.set(2, 1, 9.0)
    assert g.get(2, 1) == 9.0
    assert g.in_bounds(2, 1) and not g.in_bounds(3, 1) and not g.in_bounds(0, -1)


def test_min_max_mean():
    g = Grid(2, 1)
    g.set(0, 0, 10.0)
    g.set(1, 0, 30.0)
    assert (g.min(), g.max(), g.mean()) == (10.0, 30.0, 20.0)


def test_normalize():
    g = Grid(2, 1)
    g.set(0, 0, 10.0)
    g.set(1, 0, 30.0)
    g.normalize()
    assert g.min() == 0.0 and g.max() == 1.0
