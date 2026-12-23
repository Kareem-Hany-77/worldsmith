from worldsmith.models.grid import Grid
from worldsmith.models.rainfall_map import RainfallMap


def test_rainfall_map_is_a_grid():
    r = RainfallMap(3, 2, fill=500.0)
    assert isinstance(r, Grid) and r.mean() == 500.0
