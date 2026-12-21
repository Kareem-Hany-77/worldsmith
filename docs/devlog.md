# Devlog

## Day 1
- Set up the repo: Flutter app, Python engine, docs.
- Added a deterministic seeded RNG (`WorldRNG`) with child streams per subsystem.

## Day 2
- Added 2D value noise and fractal (fBm) layering in `noise.py`.
- Added the `Heightmap` class and `generate_heightmap(seed)`: same seed, same terrain.
- Added a preview: ASCII in the terminal and a stdlib-only PNG writer.
- First look at a generated world with `python scripts/preview_world.py`.

## Day 3
- Added sea level: pick a target land fraction and the engine finds the matching elevation.
- Added `TerrainMap` with terrain types: deep ocean, ocean, beach, lowland, highland, mountain.
- Flood fill finds landmasses and splits them into continents and islands.
- The preview now shows water depth, beaches and snowcaps, plus continent stats.
