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
