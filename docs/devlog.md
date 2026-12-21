# Devlog

## Day 1
- Set up the repo: Flutter app, Python engine, docs.
- Added a deterministic seeded RNG (`WorldRNG`) with child streams per subsystem.

## Day 2
- Added 2D value noise and fractal (fBm) layering in `noise.py`.
- Added the `Heightmap` class and `generate_heightmap(seed)`: same seed, same terrain.
- Added a preview: ASCII in the terminal and a stdlib-only PNG writer.
- First look at a generated world with `python scripts/preview_world.py`.
