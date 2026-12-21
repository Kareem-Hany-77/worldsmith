"""Generate a world heightmap and preview it.

Run from the engine folder:
    python scripts/preview_world.py            # random-looking default seed
    python scripts/preview_world.py hello      # your own seed
"""
import sys
from pathlib import Path

from worldsmith.heightmap import generate_heightmap
from worldsmith.preview import save_png, to_ascii

seed = sys.argv[1] if len(sys.argv) > 1 else "worldsmith"
hm = generate_heightmap(seed)

print(to_ascii(hm))
out = Path(__file__).resolve().parent.parent / "preview.png"
save_png(hm, str(out))
print(f"\nSeed: {seed}")
print(f"Saved {out}")
