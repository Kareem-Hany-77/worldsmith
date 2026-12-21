"""Generate a world and preview it with oceans and continents.

Run from the engine folder:
    python scripts/preview_world.py              # default seed
    python scripts/preview_world.py hello        # your own seed
    python scripts/preview_world.py hello 0.5    # seed + land fraction (0-1)
"""
import sys
from pathlib import Path

from worldsmith.heightmap import generate_heightmap
from worldsmith.preview import save_png, to_ascii
from worldsmith.terrain import build_terrain

seed = sys.argv[1] if len(sys.argv) > 1 else "worldsmith"
land_fraction = float(sys.argv[2]) if len(sys.argv) > 2 else 0.35

hm = generate_heightmap(seed)
world = build_terrain(hm, land_fraction)

print(to_ascii(hm, world.sea_level))

masses = world.landmasses()
continents = [m for m in masses if m.is_continent]
islands = [m for m in masses if not m.is_continent]

print(f"\nSeed: {seed}")
print(f"Sea level: {world.sea_level:.3f}")
print(f"Land: {world.land_fraction() * 100:.1f}%")
print(f"Continents: {len(continents)}  Islands: {len(islands)}")
for i, m in enumerate(continents, 1):
    print(f"  Continent {i}: {m.size} cells")

out = Path(__file__).resolve().parent.parent / "preview.png"
save_png(hm, str(out), sea_level=world.sea_level)
print(f"Saved {out}")
