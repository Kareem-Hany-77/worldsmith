from worldsmith.models.heightmap import Heightmap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.services.landmass_finder import find_landmasses


def make_map(rows):
    hm = Heightmap(len(rows[0]), len(rows))
    for y, row in enumerate(rows):
        for x, v in enumerate(row):
            hm.set(x, y, v)
    return hm


def test_landmasses_are_found_and_sorted():
    hm = make_map(
        [
            [1, 1, 0, 0, 0, 0],
            [1, 1, 0, 0, 1, 0],
            [0, 0, 0, 0, 0, 0],
            [0, 1, 1, 1, 0, 0],
        ]
    )
    masses = find_landmasses(TerrainMap(hm, 0.5))
    assert [m.size for m in masses] == [4, 3, 1]


def test_diagonal_cells_are_not_connected():
    hm = make_map([[1, 0], [0, 1]])
    assert len(find_landmasses(TerrainMap(hm, 0.5))) == 2


def test_continent_vs_island():
    hm = make_map([[1] * 5 + [0] * 5] * 10)
    hm.set(9, 9, 1)
    masses = find_landmasses(TerrainMap(hm, 0.5))
    assert masses[0].is_continent and not masses[-1].is_continent
