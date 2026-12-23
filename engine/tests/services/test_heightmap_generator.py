from worldsmith.services.heightmap_generator import generate_heightmap


def test_same_seed_same_map():
    assert generate_heightmap("abc").data == generate_heightmap("abc").data


def test_different_seed_different_map():
    assert generate_heightmap("abc").data != generate_heightmap("xyz").data


def test_generated_map_is_normalized():
    hm = generate_heightmap("abc", 32, 16)
    assert hm.min() == 0.0 and hm.max() == 1.0
