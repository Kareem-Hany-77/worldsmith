import pytest

from worldsmith.models.biome_map import BiomeMap
from worldsmith.models.biome_type import Biome


def test_default_fill_and_size():
    b = BiomeMap(4, 3)
    assert (b.width, b.height) == (4, 3)
    assert b.get(3, 2) == Biome.OCEAN


def test_invalid_size():
    with pytest.raises(ValueError):
        BiomeMap(0, 2)


def test_set_get_and_counts():
    b = BiomeMap(2, 2)
    b.set(0, 0, Biome.DESERT)
    b.set(1, 0, Biome.DESERT)
    b.set(0, 1, Biome.TAIGA)
    counts = b.counts()
    assert counts[Biome.DESERT] == 2 and counts[Biome.TAIGA] == 1 and counts[Biome.OCEAN] == 1


def test_land_only_counts_skip_water():
    b = BiomeMap(2, 1)
    b.set(0, 0, Biome.SAVANNA)
    assert list(b.counts(land_only=True)) == [Biome.SAVANNA]


def test_biome_helpers():
    assert Biome.SEA_ICE.is_water and not Biome.DESERT.is_water
    assert Biome.TEMPERATE_RAINFOREST.label == "Temperate Rainforest"
