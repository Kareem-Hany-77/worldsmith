# Worldsmith

A world that writes its own history.

Worldsmith simulates a fictional world from a single seed: terrain, climate,
civilizations, languages, religions and wars across centuries. A Flutter atlas
lets you zoom into the map and scrub through time.

## Structure
- `engine/` - Python simulation
- `app/` - Flutter atlas viewer
- `docs/` - devlog and design notes

## Try it
```
cd engine
python scripts/preview_world.py myseed
```

## Status
Day 2: seeded terrain heightmap with ASCII and PNG preview.
