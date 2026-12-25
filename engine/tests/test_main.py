import json

import main


def test_export_world_writes_the_file(tmp_path):
    written = main.export_world("abc", 0.4, tmp_path / "out" / "world.json")
    assert written == [tmp_path / "out" / "world.json"]
    assert json.loads(written[0].read_text(encoding="utf-8"))["seed"] == "abc"


def test_export_world_copies_for_the_app(tmp_path):
    out, app = tmp_path / "out" / "world.json", tmp_path / "app" / "assets" / "world.json"
    written = main.export_world("abc", 0.4, out, app)
    assert written == [out, app]
    assert app.read_bytes() == out.read_bytes()
