# Worldsmith

A world that writes its own history.

Worldsmith simulates a fictional world from a single seed: terrain, climate,
civilizations, languages, religions and wars across centuries. A Flutter atlas
lets you zoom into the map and scrub through time.

![Biomes](docs/day6-biomes.png)

| Terrain | Temperature | Rainfall |
|---|---|---|
| ![Terrain](docs/day6-terrain.png) | ![Temperature](docs/day6-temperature.png) | ![Rainfall](docs/day6-rainfall.png) |

## Structure
- `engine/` - Python simulation
  - `worldsmith/core/` shared basics (seeded RNG)
  - `worldsmith/models/` data containers (grids, maps, the world)
  - `worldsmith/services/` generators and algorithms
  - `worldsmith/rendering/` PNG and ASCII output
  - `worldsmith/exporting/` JSON export for the app
  - `main.py` command line entry point
- `app/` - Flutter atlas viewer
- `docs/` - devlog, design notes and the [world file format](docs/world-format.md)

## Try it
```
cd engine
python main.py preview myseed 0.4     # images in engine/output/
python main.py export myseed 0.4      # world.json for the Flutter app
```
The second value is how much of the world is land (0 to 1).

## Status
Day 7: JSON export for the Flutter app.
