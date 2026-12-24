from worldsmith.models.biome_type import Biome
from worldsmith.rendering.biome_palette import BIOME_COLORS, biome_color
from worldsmith.rendering.biome_renderer import save_biome_png
from worldsmith.services.world_generator import generate_world


def test_every_biome_has_a_distinct_color():
    assert set(BIOME_COLORS) == set(Biome)
    assert len({biome_color(b) for b in Biome}) == len(Biome)


def test_biome_png_written(tmp_path):
    out = tmp_path / "biomes.png"
    save_biome_png(generate_world("abc", 16, 8).biomes, str(out), cell=2)
    assert out.read_bytes().startswith(b"\x89PNG")
