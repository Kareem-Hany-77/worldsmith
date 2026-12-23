# Devlog

## Day 1
- Set up the repo: Flutter app, Python engine, docs.
- Added a deterministic seeded RNG (`WorldRNG`) with child streams per subsystem.

## Day 2
- Added 2D value noise and fractal (fBm) layering in `noise.py`.
- Added the `Heightmap` class and `generate_heightmap(seed)`: same seed, same terrain.
- Added a preview: ASCII in the terminal and a stdlib-only PNG writer.

## Day 3
- Added sea level: pick a target land fraction and the engine finds the matching elevation.
- Added terrain types (deep ocean to mountain) and flood-fill landmass detection.
- The preview now shows water depth, beaches and snowcaps, plus continent stats.

## Day 4
- Restructured the engine into `core/`, `models/`, `services/` and `rendering/`, with `main.py` as the only file outside the folders. Behaviour is unchanged: same seed, same world.
- Added a shared `Grid` model; `Heightmap` and `TemperatureMap` build on it.
- Added the temperature map: latitude sets the base climate, altitude cools the land, a little noise keeps bands from being straight lines.
- New entry point: `python main.py preview <seed> <land fraction>` writes a terrain and a temperature image.
