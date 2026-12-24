from worldsmith.models.biome_type import Biome
from worldsmith.services.biome_classifier import classify_land_biome, classify_water_biome


def test_cold_land():
    assert classify_land_biome(-30, 500) == Biome.ICE_CAP
    assert classify_land_biome(-10, 500) == Biome.TUNDRA


def test_boreal_band():
    assert classify_land_biome(3, 700) == Biome.TAIGA
    assert classify_land_biome(3, 100) == Biome.TUNDRA


def test_temperate_band_by_rainfall():
    assert classify_land_biome(12, 100) == Biome.DESERT
    assert classify_land_biome(12, 400) == Biome.STEPPE
    assert classify_land_biome(12, 1000) == Biome.TEMPERATE_FOREST
    assert classify_land_biome(12, 2000) == Biome.TEMPERATE_RAINFOREST


def test_tropical_band_by_rainfall():
    assert classify_land_biome(27, 100) == Biome.DESERT
    assert classify_land_biome(27, 500) == Biome.SAVANNA
    assert classify_land_biome(27, 1200) == Biome.TROPICAL_FOREST
    assert classify_land_biome(27, 2500) == Biome.RAINFOREST


def test_wetter_is_never_drier_in_the_tropics():
    order = [Biome.DESERT, Biome.SAVANNA, Biome.TROPICAL_FOREST, Biome.RAINFOREST]
    seen = [order.index(classify_land_biome(27, mm)) for mm in range(0, 4000, 50)]
    assert seen == sorted(seen)


def test_water_biomes():
    assert classify_water_biome(-15, is_deep=True) == Biome.SEA_ICE
    assert classify_water_biome(10, is_deep=True) == Biome.DEEP_OCEAN
    assert classify_water_biome(10, is_deep=False) == Biome.OCEAN
