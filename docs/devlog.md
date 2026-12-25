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
- Restructured the engine into `core/`, `models/`, `services/` and `rendering/`, with `main.py` as the only file outside the folders. Same seed, same world.
- Added a shared `Grid` model; `Heightmap` and `TemperatureMap` build on it.
- Added the temperature map: latitude sets the base climate, altitude cools the land.

## Day 5
- Added rainfall. Wind carries moisture along each row: warm oceans fill the air, rain falls a little everywhere and a lot when the wind climbs a slope.
- Rain uses up the moisture, so mountains leave dry rain shadows behind them and the deep inland is dry.
- Added a `World` model and `generate_world(seed)` so `main.py` stays short as layers pile up.

## Day 6
- Added biomes: temperature picks the climate band, rainfall picks the biome. Polar seas freeze into sea ice.
- Retuned the climate after checking 8 seeds: a third of all land was coming out as ice. Poles are now -20 C and mountains cool by up to 28 C.

## Day 7
- Added the JSON export, the bridge to the Flutter app. New `exporting/` folder because JSON files did not fit any of the four existing ones.
- Layers are flat lists of whole numbers (elevation in thousandths, temperature in tenths of a degree), so the file stays small: about 130 KB for a 128 x 64 world.
- Biome and terrain ids come with a legend, including the biome colours, so the app never has to guess what an id means.
- Same seed in, byte-identical file out. Tests decode the file and compare it with the original world.
- `python main.py export hello 0.4` writes `engine/output/world.json` and copies it to `app/assets/world.json`.
- Wrote down the format in `docs/world-format.md`.
