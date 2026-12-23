# Worldsmith

A world that writes its own history.

Worldsmith simulates a fictional world from a single seed: terrain, climate,
civilizations, languages, religions and wars across centuries. A Flutter atlas
lets you zoom into the map and scrub through time.

| Terrain | Temperature |
|---|---|
| ![Terrain](docs/day4-terrain.png) | ![Temperature](docs/day4-temperature.png) |

## Structure
- `engine/` - Python simulation
  - `worldsmith/core/` shared basics (seeded RNG)
  - `worldsmith/models/` data containers (grids, maps)
  - `worldsmith/services/` generators and algorithms
  - `worldsmith/rendering/` ASCII and PNG output
  - `main.py` command line entry point
- `app/` - Flutter atlas viewer
- `docs/` - devlog and design notes

## Try it
```
cd engine
python main.py preview myseed 0.4
```
The second value is how much of the world is land (0 to 1). Images are saved in `engine/output/`.

## Status
Day 4: restructured engine, temperature map.
