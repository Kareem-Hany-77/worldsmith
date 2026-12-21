import pytest

from worldsmith.heightmap import Heightmap, generate_heightmap


def test_dimensions_and_fill():
    hm = Heightmap(4, 3, fill=0.5)
    assert (hm.width, hm.height) == (4, 3)
    assert hm.get(3, 2) == 0.5


def test_invalid_size():
    with pytest.raises(ValueError):
        Heightmap(0, 5)


def test_normalize():
    hm = Heightmap(2, 1)
    hm.set(0, 0, 10.0)
    hm.set(1, 0, 30.0)
    hm.normalize()
    assert hm.min() == 0.0 and hm.max() == 1.0


def test_same_seed_same_map():
    assert generate_heightmap("abc").data == generate_heightmap("abc").data


def test_different_seed_different_map():
    assert generate_heightmap("abc").data != generate_heightmap("xyz").data


def test_generated_map_is_normalized():
    hm = generate_heightmap("abc", 32, 16)
    assert hm.min() == 0.0 and hm.max() == 1.0
