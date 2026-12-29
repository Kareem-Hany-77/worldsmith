import json
from pathlib import Path

from worldsmith.exporting.layer_encoder import encode_ids, encode_numbers
from worldsmith.exporting.legends import biome_id, biome_legend, terrain_id, terrain_legend
from worldsmith.exporting.realm_encoder import civilization_to_dict
from worldsmith.models.world import World
from worldsmith.services.landmass_finder import find_landmasses

FORMAT_VERSION = 2
ELEVATION_SCALE = 1000  # elevation in thousandths
TEMPERATURE_SCALE = 10  # temperature in tenths of a degree Celsius
RAINFALL_SCALE = 1  # rainfall in whole millimetres per year


def world_to_dict(world: World) -> dict:
    """Everything the Flutter app needs, as plain JSON-friendly data."""
    terrain = world.terrain
    w, h = terrain.width, terrain.height
    return {
        "format_version": FORMAT_VERSION,
        "seed": world.seed,
        "width": w,
        "height": h,
        "wraps_horizontally": True,
        "layout": "row-major: cell (x, y) is at index y * width + x",
        "sea_level": round(terrain.sea_level, 4),
        "land_fraction": round(terrain.land_fraction(), 4),
        "layers": {
            "elevation": encode_numbers(world.heightmap, ELEVATION_SCALE),
            "temperature": encode_numbers(world.temperature, TEMPERATURE_SCALE),
            "rainfall": encode_numbers(world.rainfall, RAINFALL_SCALE),
            "terrain": {
                "legend": terrain_legend(),
                "data": encode_ids(w, h, lambda x, y: terrain_id(terrain.classify(x, y))),
            },
            "biomes": {
                "legend": biome_legend(),
                "data": encode_ids(w, h, lambda x, y: biome_id(world.biomes.get(x, y))),
            },
        },
        "landmasses": [
            {
                "size": m.size,
                "is_continent": m.is_continent,
                "center": [round(m.center[0], 1), round(m.center[1], 1)],
            }
            for m in find_landmasses(terrain)
        ],
        "history": civilization_to_dict(world.civilizations),
    }


def world_to_json(world: World) -> str:
    """Compact JSON text. Same world in, identical text out."""
    return json.dumps(world_to_dict(world), separators=(",", ":"))


def save_world_json(world: World, path) -> Path:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(world_to_json(world), encoding="utf-8")
    return path
