# world.json format (version 1)

The Python engine writes this file and the Flutter app reads it. The app never calls Python:
it just loads `assets/world.json`.

Create it with:

```
cd engine
python main.py export hello 0.4
```

That saves `engine/output/world.json` and copies it to `app/assets/world.json`.

## Top level

| Field | Meaning |
|---|---|
| `format_version` | Always `1` for now. The app should check it. |
| `seed` | The seed text the world was generated from. |
| `width`, `height` | Map size in cells. |
| `wraps_horizontally` | `true`: the east edge connects to the west edge. |
| `sea_level` | Elevation (0 to 1) where land starts. |
| `land_fraction` | Share of cells that are land (0 to 1). |
| `layers` | The map data, see below. |
| `landmasses` | Continents and islands, biggest first. |

## Reading cells

Every layer is one flat list, row by row. The cell at column `x`, row `y` is at index
`y * width + x`.

## Layers

| Layer | How to decode |
|---|---|
| `elevation` | `data[i] / scale` gives 0 to 1 (`scale` is 1000). |
| `temperature` | `data[i] / scale` gives degrees Celsius (`scale` is 10). |
| `rainfall` | `data[i] / scale` gives millimetres per year (`scale` is 1). |
| `terrain` | `data[i]` is an id. Look it up in the layer's `legend`. |
| `biomes` | `data[i]` is an id. Look it up in the layer's `legend`, which also has a `label`, a `water` flag and an `[r, g, b]` colour. |

## Landmasses

```json
{ "size": 3042, "is_continent": true, "center": [70.9, 32.1] }
```

`center` is the average (x, y) cell position, handy for placing a label on the map.

## Rules for changing the format

- New fields can be added any time.
- Renaming or removing a field means bumping `format_version`.
- The same seed and land fraction always produce a byte-identical file.
