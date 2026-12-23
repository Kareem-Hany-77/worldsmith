from worldsmith.rendering.png_writer import write_png
from worldsmith.rendering.temperature_palette import temperature_color
from worldsmith.rendering.temperature_renderer import save_temperature_png
from worldsmith.rendering.terrain_renderer import save_terrain_png
from worldsmith.services.heightmap_generator import generate_heightmap
from worldsmith.services.temperature_generator import generate_temperature
from worldsmith.services.terrain_builder import build_terrain

PNG_MAGIC = b"\x89PNG\r\n\x1a\n"


def test_write_png(tmp_path):
    out = tmp_path / "plain.png"
    write_png(str(out), 3, 2, lambda x, y: (x * 50, y * 100, 0), cell=2)
    assert out.read_bytes().startswith(PNG_MAGIC)


def test_terrain_png(tmp_path):
    out = tmp_path / "terrain.png"
    save_terrain_png(generate_heightmap("abc", 8, 4), str(out), cell=2, sea_level=0.4)
    assert out.read_bytes().startswith(PNG_MAGIC)


def test_temperature_png_with_and_without_terrain(tmp_path):
    terrain = build_terrain(generate_heightmap("abc", 8, 4))
    temps = generate_temperature(terrain, "abc")
    plain, tinted = tmp_path / "a.png", tmp_path / "b.png"
    save_temperature_png(temps, str(plain), cell=2)
    save_temperature_png(temps, str(tinted), cell=2, terrain=terrain)
    assert plain.read_bytes().startswith(PNG_MAGIC)
    assert tinted.read_bytes().startswith(PNG_MAGIC)


def test_temperature_color_clamps_and_blends():
    assert temperature_color(-100) == temperature_color(-30)
    assert temperature_color(100) == temperature_color(35)
    assert temperature_color(0.0) != temperature_color(10.0)
