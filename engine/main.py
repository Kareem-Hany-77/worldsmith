"""Worldsmith command line. Run from the engine folder.

    python main.py preview                   # default seed
    python main.py preview hello             # your own seed
    python main.py preview hello 0.4         # seed + land fraction (0-1)

Images are written to engine/output/.
"""
import argparse
from pathlib import Path

from worldsmith.rendering.ascii_renderer import to_ascii
from worldsmith.rendering.temperature_renderer import save_temperature_png
from worldsmith.rendering.terrain_renderer import save_terrain_png
from worldsmith.services.heightmap_generator import generate_heightmap
from worldsmith.services.landmass_finder import find_landmasses
from worldsmith.services.temperature_generator import generate_temperature
from worldsmith.services.terrain_builder import build_terrain

OUTPUT_DIR = Path(__file__).resolve().parent / "output"


def preview(seed: str, land_fraction: float) -> None:
    hm = generate_heightmap(seed)
    terrain = build_terrain(hm, land_fraction)
    temps = generate_temperature(terrain, seed)

    print(to_ascii(hm, terrain.sea_level))

    masses = find_landmasses(terrain)
    continents = [m for m in masses if m.is_continent]
    islands = [m for m in masses if not m.is_continent]

    print(f"\nSeed: {seed}")
    print(f"Sea level: {terrain.sea_level:.3f}")
    print(f"Land: {terrain.land_fraction() * 100:.1f}%")
    print(f"Continents: {len(continents)}  Islands: {len(islands)}")
    for i, m in enumerate(continents, 1):
        print(f"  Continent {i}: {m.size} cells")
    print(f"Temperature: {temps.min():.1f} C to {temps.max():.1f} C (average {temps.mean():.1f} C)")

    OUTPUT_DIR.mkdir(exist_ok=True)
    terrain_path = OUTPUT_DIR / "terrain.png"
    temperature_path = OUTPUT_DIR / "temperature.png"
    save_terrain_png(hm, str(terrain_path), sea_level=terrain.sea_level)
    save_temperature_png(temps, str(temperature_path), terrain=terrain)
    print(f"Saved {terrain_path}")
    print(f"Saved {temperature_path}")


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
