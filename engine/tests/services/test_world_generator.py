from worldsmith.services.world_generator import generate_world


def test_world_has_every_layer_with_matching_size():
    w = generate_world("abc", 48, 24, land_fraction=0.4)
    for layer in (w.heightmap, w.temperature, w.rainfall):
        assert (layer.width, layer.height) == (48, 24)
    assert (w.terrain.width, w.terrain.height) == (48, 24)
    assert (w.biomes.width, w.biomes.height) == (48, 24)
    assert w.seed == "abc"


def test_same_seed_same_world():
    a, b = generate_world("abc", 48, 24), generate_world("abc", 48, 24)
    assert a.heightmap.data == b.heightmap.data
    assert a.temperature.data == b.temperature.data
    assert a.rainfall.data == b.rainfall.data
    assert a.biomes.data == b.biomes.data


def test_different_seed_different_world():
    assert generate_world("abc", 48, 24).rainfall.data != generate_world("xyz", 48, 24).rainfall.data


def test_land_fraction_is_respected():
    w = generate_world("abc", 64, 32, land_fraction=0.5)
    assert abs(w.terrain.land_fraction() - 0.5) < 0.02
