from worldsmith.exporting.legends import biome_id, biome_legend, terrain_id, terrain_legend
from worldsmith.models.biome_type import Biome
from worldsmith.models.terrain_type import Terrain


def test_biome_legend_covers_every_biome_with_matching_ids():
    legend = biome_legend()
    assert [e["id"] for e in legend] == list(range(len(Biome)))
    for entry, biome in zip(legend, Biome):
        assert entry["key"] == biome.value and entry["id"] == biome_id(biome)
        assert entry["water"] == biome.is_water


def test_biome_colors_are_valid_rgb():
    for entry in biome_legend():
        assert len(entry["color"]) == 3
        assert all(isinstance(c, int) and 0 <= c <= 255 for c in entry["color"])


def test_terrain_legend_covers_every_terrain():
    legend = terrain_legend()
    assert [e["key"] for e in legend] == [t.value for t in Terrain]
    assert legend[terrain_id(Terrain.OCEAN)]["water"] is True
    assert legend[terrain_id(Terrain.MOUNTAIN)]["water"] is False
