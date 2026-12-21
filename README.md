# Worldsmith

A world that writes its own history.

Worldsmith simulates a fictional world from a single seed: terrain, climate,
civilizations, languages, religions and wars across centuries. A Flutter atlas
lets you zoom into the map and scrub through time.

![Generated world](docs/day3-preview.png)

## Structure
- `engine/` - Python simulation
- `app/` - Flutter atlas viewer
- `docs/` - devlog and design notes

## Try it
```
cd engine
python scripts/preview_world.py myseed 0.4
```
The second number is how much of the world is land (0 to 1).

## Status
Day 3: sea level, terrain types and continent detection.
