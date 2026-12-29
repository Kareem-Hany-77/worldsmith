from worldsmith.rendering.realm_palette import hex_to_rgb, tint
from worldsmith.rendering.realm_renderer import save_realm_png
from worldsmith.services.world_generator import generate_world


def test_hex_to_rgb():
    assert hex_to_rgb("#a63d2f") == (166, 61, 47)


def test_tint_blends():
    assert tint((0, 0, 0), (100, 200, 50), 0.5) == (50, 100, 25)
    assert tint((9, 9, 9), (100, 100, 100), 0) == (9, 9, 9)


def test_realm_png_is_written(tmp_path):
    world = generate_world("pic", 32, 16, land_fraction=0.4)
    path = tmp_path / "realms.png"
    save_realm_png(world, 1000, str(path), cell=2)
    assert path.read_bytes().startswith(b"\x89PNG")
