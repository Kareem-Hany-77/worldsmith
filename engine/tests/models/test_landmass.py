from worldsmith.models.landmass import Landmass


def test_size_and_center():
    m = Landmass([(0, 0), (2, 0), (0, 2), (2, 2)], is_continent=False)
    assert m.size == 4
    assert m.center == (1.0, 1.0)


def test_center_of_single_cell():
    assert Landmass([(5, 7)], True).center == (5.0, 7.0)
