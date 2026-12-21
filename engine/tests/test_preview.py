from worldsmith.heightmap import generate_heightmap
from worldsmith.preview import save_png, to_ascii


def test_ascii_shape():
    hm = generate_heightmap("abc", 20, 10)
    lines = to_ascii(hm).split("\n")
    assert len(lines) == 10 and all(len(line) == 20 for line in lines)


def test_png_written(tmp_path):
    out = tmp_path / "map.png"
    save_png(generate_heightmap("abc", 8, 4), str(out), cell=2)
    assert out.read_bytes().startswith(b"\x89PNG")


def test_ascii_marks_water_with_sea_level():
    hm = generate_heightmap("abc", 20, 10)
    assert "~" in to_ascii(hm, sea_level=0.5)
    assert "~" not in to_ascii(hm)


def test_png_with_sea_level(tmp_path):
    out = tmp_path / "sea.png"
    save_png(generate_heightmap("abc", 8, 4), str(out), cell=2, sea_level=0.4)
    assert out.read_bytes().startswith(b"\x89PNG")
