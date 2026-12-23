from worldsmith.rendering.ascii_renderer import to_ascii
from worldsmith.services.heightmap_generator import generate_heightmap


def test_ascii_shape():
    hm = generate_heightmap("abc", 20, 10)
    lines = to_ascii(hm).split("\n")
    assert len(lines) == 10 and all(len(line) == 20 for line in lines)


def test_ascii_marks_water_with_sea_level():
    hm = generate_heightmap("abc", 20, 10)
    assert "~" in to_ascii(hm, sea_level=0.5)
    assert "~" not in to_ascii(hm)
