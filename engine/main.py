"""Worldsmith command line. Run from the engine folder.

    python main.py preview                   # default seed
    python main.py preview hello             # your own seed
    python main.py preview hello 0.4         # seed + land fraction (0-1)
    python main.py preview hello 0.4 --year 1200   # realms picture for that year

    python main.py export hello 0.4          # save world.json for the Flutter app

Images and world.json are written to engine/output/. The export is also copied
to app/assets/world.json so the app can load it.
"""
import argparse
import shutil
from pathlib import Path

from worldsmith.exporting.world_exporter import save_world_json
from worldsmith.rendering.ascii_renderer import to_ascii
from worldsmith.rendering.biome_renderer import save_biome_png
from worldsmith.rendering.rainfall_renderer import save_rainfall_png
from worldsmith.rendering.realm_renderer import save_realm_png
from worldsmith.rendering.temperature_renderer import save_temperature_png
from worldsmith.rendering.terrain_renderer import save_terrain_png
from worldsmith.services.landmass_finder import find_landmasses
from worldsmith.services.world_generator import generate_world

ENGINE_DIR = Path(__file__).resolve().parent
OUTPUT_DIR = ENGINE_DIR / "output"
APP_DIR = ENGINE_DIR.parent / "app"


def preview(seed: str, land_fraction: float, year: int = 1000) -> None:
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

    print("\nRealms:")
    for r in world.civilizations.realms:
        fell = f"fell {r.fell}" if r.fell is not None else "still standing"
        print(f"  {r.name:<12} founded {r.founded:>4}, {fell}; {len(r.towns)} towns")

    civ = world.civilizations
    print("\nWars:")
    for w in civ.wars:
        who = civ.realms[w.winner].name if w.winner is not None else "nobody (stalemate)"
        print(f"  {w.start:>4}-{w.end:<4} {w.name}; won by {who}")
    print("\nLanguages:")
    for l in civ.languages:
        parent = civ.languages[l.parent].name if l.parent is not None else "a root language"
        print(f"  {l.name:<14} from {parent}; sun = {l.words['sun']}, sea = {l.words['sea']}")
    print("\nWonders:")
    for w in civ.wonders:
        print(f"  {w.year:>4} {w.name} ({civ.realms[w.realm].name})")

    OUTPUT_DIR.mkdir(exist_ok=True)
    outputs = {
        "realms.png": lambda p: save_realm_png(world, year, p),
        "terrain.png": lambda p: save_terrain_png(world.heightmap, p, sea_level=terrain.sea_level),
        "temperature.png": lambda p: save_temperature_png(temps, p, terrain=terrain),
        "rainfall.png": lambda p: save_rainfall_png(rain, p, terrain=terrain),
        "biomes.png": lambda p: save_biome_png(world.biomes, p),
    }
    for name, save in outputs.items():
        path = OUTPUT_DIR / name
        save(str(path))
        print(f"Saved {path}")


MAP_SIZES = {"small": (96, 48), "medium": (128, 64), "large": (256, 128)}


def export_world(
    seed: str, land_fraction: float, output_path: Path, app_path=None, size: str = "medium"
) -> list:
    """Generate a world and save it as JSON. Returns every file written."""
    width, height = MAP_SIZES[size]
    world = generate_world(seed, width=width, height=height, land_fraction=land_fraction)
    written = [save_world_json(world, output_path)]
    if app_path is not None:
        app_path = Path(app_path)
        app_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(output_path, app_path)
        written.append(app_path)
    return written


def export(seed: str, land_fraction: float, size: str = "medium") -> None:
    app_copy = APP_DIR / "assets" / "world.json" if APP_DIR.is_dir() else None
    for path in export_world(seed, land_fraction, OUTPUT_DIR / "world.json", app_copy, size):
        print(f"Saved {path} ({path.stat().st_size / 1024:.0f} KB)")
    if app_copy is None:
        print("No app folder next to the engine, so nothing was copied for Flutter.")


def main() -> None:
    parser = argparse.ArgumentParser(description="Worldsmith world generator")
    sub = parser.add_subparsers(dest="command", required=True)

    for name, helptext in (
        ("preview", "generate a world and save preview images"),
        ("export", "generate a world and save world.json for the Flutter app"),
    ):
        p = sub.add_parser(name, help=helptext)
        p.add_argument("seed", nargs="?", default="worldsmith")
        p.add_argument("land_fraction", nargs="?", type=float, default=0.35)
        if name == "preview":
            p.add_argument("--year", type=int, default=1000, help="year shown in realms.png")
        else:
            p.add_argument("--size", choices=list(MAP_SIZES), default="medium", help="map size")

    args = parser.parse_args()
    if args.command == "preview":
        preview(args.seed, args.land_fraction, args.year)
    elif args.command == "export":
        export(args.seed, args.land_fraction, args.size)


if __name__ == "__main__":
    main()
