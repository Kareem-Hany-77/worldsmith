"""Worldsmith command line. Run from the engine folder.

    python main.py preview                   # default seed
    python main.py preview hello             # your own seed
    python main.py preview hello 0.4         # seed + land fraction (0-1)

Images are written to engine/output/.
"""
import argparse
from pathlib import Path

from worldsmith.rendering.ascii_renderer import to_ascii
from worldsmith.rendering.biome_renderer import save_biome_png
from worldsmith.rendering.rainfall_renderer import save_rainfall_png
from worldsmith.rendering.temperature_renderer import save_temperature_png
from worldsmith.rendering.terrain_renderer import save_terrain_png
from worldsmith.services.landmass_finder import find_landmasses
from worldsmith.services.world_generator import generate_world

OUTPUT_DIR = Path(__file__).resolve().parent / "output"


def preview(seed: str, land_fraction: float) -> None:
    world = generate_world(seed, land_fraction=land_fraction)
    terrain, temps, rain = world.terrain, world.temperature, world.rainfall

    print(to_ascii(world.heightmap, terrain.sea_level))

    masses = find_landmasses(terrain)
    continents = [m for m in masses if m.is_continent]
    islands = [m for m in masses if not m.is_continent]

    land_rain = [
        rain.get(x, y)
        for y in range(rain.height)
        for x in range(rain.width)
        if terrain.is_land(x, y)
    ]

    print(f"\nSeed: {world.seed}")
    print(f"Sea level: {terrain.sea_level:.3f}")
    print(f"Land: {terrain.land_fraction() * 100:.1f}%")
    print(f"Continents: {len(continents)}  Islands: {len(islands)}")
    for i, m in enumerate(continents, 1):
        print(f"  Continent {i}: {m.size} cells")
    print(f"Temperature: {temps.min():.1f} C to {temps.max():.1f} C (average {temps.mean():.1f} C)")
    if land_rain:
        print(
            f"Land rainfall: {min(land_rain):.0f} to {max(land_rain):.0f} mm/year "
            f"(average {sum(land_rain) / len(land_rain):.0f})"
        )

    land_biomes = world.biomes.counts(land_only=True)
    land_cells = sum(land_biomes.values())
    if land_cells:
        print("Biomes (share of land):")
        for biome, n in land_biomes.most_common():
            print(f"  {biome.label:<22}{n / land_cells * 100:5.1f}%")

    OUTPUT_DIR.mkdir(exist_ok=True)
    outputs = {
        "terrain.png": lambda p: save_terrain_png(world.heightmap, p, sea_level=terrain.sea_level),
        "temperature.png": lambda p: save_temperature_png(temps, p, terrain=terrain),
        "rainfall.png": lambda p: save_rainfall_png(rain, p, terrain=terrain),
        "biomes.png": lambda p: save_biome_png(world.biomes, p),
    }
    for name, save in outputs.items():
        path = OUTPUT_DIR / name
        save(str(path))
        print(f"Saved {path}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Worldsmith world generator")
    sub = parser.add_subparsers(dest="command", required=True)

    p = sub.add_parser("preview", help="generate a world and save preview images")
    p.add_argument("seed", nargs="?", default="worldsmith")
    p.add_argument("land_fraction", nargs="?", type=float, default=0.35)

    args = parser.parse_args()
    if args.command == "preview":
        preview(args.seed, args.land_fraction)


if __name__ == "__main__":
    main()
