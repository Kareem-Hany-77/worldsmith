from worldsmith.models.grid import Grid
from worldsmith.models.heightmap import Heightmap
from worldsmith.models.temperature_map import TemperatureMap


def test_heightmap_is_a_grid():
    hm = Heightmap(3, 3, fill=0.2)
    assert isinstance(hm, Grid) and hm.get(1, 1) == 0.2


def test_temperature_map_is_a_grid():
    t = TemperatureMap(2, 2, fill=-5.0)
    assert isinstance(t, Grid) and t.mean() == -5.0
