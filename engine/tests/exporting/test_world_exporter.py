import json

from worldsmith.exporting.world_exporter import (
    ELEVATION_SCALE,
    RAINFALL_SCALE,
    TEMPERATURE_SCALE,
    save_world_json,
    world_to_dict,
    world_to_json,
)
from worldsmith.models.biome_type import Biome
from worldsmith.services.world_generator import generate_world

W, H = 48, 24


def make_world(seed="abc"):
    return generate_world(seed, W, H, land_fraction=0.4)


def test_top_level_fields():
    d = world_to_dict(make_world())
    assert d["format_version"] == 2
    assert (d["seed"], d["width"], d["height"]) == ("abc", W, H)
    assert d["wraps_horizontally"] is True
    assert abs(d["land_fraction"] - 0.4) < 0.02
    assert set(d["layers"]) == {"elevation", "temperature", "rainfall", "terrain", "biomes"}


def test_every_layer_has_one_value_per_cell():
    for layer in world_to_dict(make_world())["layers"].values():
        assert len(layer["data"]) == W * H


def test_ids_stay_inside_their_legends():
    layers = world_to_dict(make_world())["layers"]
    for name in ("terrain", "biomes"):
        valid = {e["id"] for e in layers[name]["legend"]}
        assert set(layers[name]["data"]) <= valid


def test_elevation_is_in_range():
    data = world_to_dict(make_world())["layers"]["elevation"]["data"]
    assert min(data) >= 0 and max(data) <= ELEVATION_SCALE


def test_decoded_layers_match_the_original_world():
    world = make_world()
    layers = world_to_dict(world)["layers"]
    for y in range(0, H, 5):
        for x in range(0, W, 5):
            i = y * W + x
            assert abs(layers["elevation"]["data"][i] / ELEVATION_SCALE - world.heightmap.get(x, y)) <= 0.0006
            assert abs(layers["temperature"]["data"][i] / TEMPERATURE_SCALE - world.temperature.get(x, y)) <= 0.06
            assert abs(layers["rainfall"]["data"][i] / RAINFALL_SCALE - world.rainfall.get(x, y)) <= 0.6
            legend = layers["biomes"]["legend"]
            assert legend[layers["biomes"]["data"][i]]["key"] == world.biomes.get(x, y).value
            terrain_key = layers["terrain"]["legend"][layers["terrain"]["data"][i]]["key"]
            assert terrain_key == world.terrain.classify(x, y).value


def test_water_ids_match_the_terrain():
    world = make_world()
    layers = world_to_dict(world)["layers"]
    biome_legend = layers["biomes"]["legend"]
    for i, bid in enumerate(layers["biomes"]["data"]):
        x, y = i % W, i // W
        assert biome_legend[bid]["water"] == (not world.terrain.is_land(x, y))


def test_landmasses_are_sorted_with_centers_inside_the_map():
    masses = world_to_dict(make_world())["landmasses"]
    sizes = [m["size"] for m in masses]
    assert sizes == sorted(sizes, reverse=True) and sizes
    for m in masses:
        cx, cy = m["center"]
        assert 0 <= cx < W and 0 <= cy < H


def test_same_world_gives_identical_text():
    assert world_to_json(make_world()) == world_to_json(make_world())


def test_different_seed_gives_different_text():
    assert world_to_json(make_world("abc")) != world_to_json(make_world("xyz"))


def test_save_writes_valid_json_and_creates_folders(tmp_path):
    out = save_world_json(make_world(), tmp_path / "deep" / "folder" / "world.json")
    loaded = json.loads(out.read_text(encoding="utf-8"))
    assert loaded["width"] == W and "layers" in loaded


def test_json_is_compact_and_standard():
    text = world_to_json(make_world())
    assert "\n" not in text and "NaN" not in text and "Infinity" not in text
    assert any(b["key"] == Biome.OCEAN.value for b in json.loads(text)["layers"]["biomes"]["legend"])


def test_history_lists_every_realm_with_a_cost_per_cell():
    history = world_to_dict(make_world())["history"]
    assert (history["start_year"], history["end_year"]) == (0, 2000)
    assert len(history["realms"]) >= 3
    for r in history["realms"]:
        assert len(r["cost"]["data"]) == W * H
        assert r["cost"]["data"][r["capital"][1] * W + r["capital"][0]] == 0
        assert r["color"].startswith("#")
        assert all(t["founded"] >= r["founded"] for t in r["towns"])


def test_the_app_can_rebuild_the_owners_from_the_exported_realms():
    world = make_world()
    history = world_to_dict(world)["history"]
    civ = world.civilizations
    year = 1200
    rebuilt = []
    for i in range(W * H):
        best, best_score = -1, None
        for r in history["realms"]:
            decline = r["decline"]
            from worldsmith.models.realm import Realm
            realm = Realm(r["id"], r["name"], r["color"], tuple(r["capital"]), r["founded"],
                          r["rise"], r["plateau"], decline, r["reach_max"])
            reach = realm.reach_at(year)
            c = r["cost"]["data"][i]
            if reach <= 0 or c < 0:
                continue
            d = c / r["cost"]["scale"]
            if d > reach + 0.05:
                continue
            score = d / reach
            if best_score is None or score < best_score:
                best, best_score = r["id"], score
        rebuilt.append(best)
    original = civ.owners_at(year)
    same = sum(a == b for a, b in zip(rebuilt, original))
    assert same / len(original) > 0.97  # costs are rounded to tenths, so edges can differ


def test_history_lists_wars_and_wonders():
    history = world_to_dict(make_world())["history"]
    ids = {r["id"] for r in history["realms"]}
    for war in history["wars"]:
        assert {war["attacker"], war["defender"]} <= ids
        assert war["winner"] in (None, war["attacker"], war["defender"])
        assert war["start"] < war["end"]
    for wonder in history["wonders"]:
        assert wonder["realm"] in ids


def test_history_lists_a_language_for_every_realm():
    history = world_to_dict(make_world())["history"]
    assert [l["realm"] for l in history["languages"]] == [r["id"] for r in history["realms"]]
    for lang in history["languages"]:
        assert lang["name"] and lang["words"]["sun"]
        assert lang["parent"] is None or lang["shifts"]
