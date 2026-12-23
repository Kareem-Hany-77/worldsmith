from worldsmith.rendering.ocean_tint import tint_ocean
from worldsmith.rendering.rainfall_palette import rainfall_color
from worldsmith.rendering.rainfall_renderer import save_rainfall_png
from worldsmith.services.world_generator import generate_world

PNG_MAGIC = b"\x89PNG\r\n\x1a\n"


def test_rainfall_color_clamps_and_blends():
    assert rainfall_color(-50) == rainfall_color(0)
    assert rainfall_color(99999) == rainfall_color(3000)
    assert rainfall_color(100.0) != rainfall_color(900.0)


def test_deserts_are_sandy_and_rainforests_are_not():
    r, g, b = rainfall_color(0)
    assert r > b
    assert rainfall_color(3000)[2] > rainfall_color(3000)[0]


def test_tint_ocean_shifts_towards_blue():
    r, g, b = tint_ocean((200, 100, 50))
    assert b > 50 and r < 200


def test_rainfall_png_with_and_without_terrain(tmp_path):
    w = generate_world("abc", 16, 8)
    plain, tinted = tmp_path / "a.png", tmp_path / "b.png"
    save_rainfall_png(w.rainfall, str(plain), cell=2)
    save_rainfall_png(w.rainfall, str(tinted), cell=2, terrain=w.terrain)
    assert plain.read_bytes().startswith(PNG_MAGIC)
    assert tinted.read_bytes().startswith(PNG_MAGIC)
