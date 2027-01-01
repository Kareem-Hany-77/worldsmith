# world.json format (version 2)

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
| `format_version` | `2`. Version 2 added `history`; every version 1 field is unchanged. |
| `seed` | The seed text the world was generated from. |
| `width`, `height` | Map size in cells. |
| `wraps_horizontally` | `true`: the east edge connects to the west edge. |
| `sea_level` | Elevation (0 to 1) where land starts. |
| `land_fraction` | Share of cells that are land (0 to 1). |
| `layers` | The map data, see below. |
| `landmasses` | Continents and islands, biggest first. |
| `history` | Realms, their towns and where they reach, see below. |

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

## History (new in version 2)

```json
"history": { "start_year": 0, "end_year": 2000, "realms": [ ... ], "wars": [ ... ], "wonders": [ ... ], "languages": [ ... ] }
```

Each realm:

| Field | Meaning |
|---|---|
| `id`, `name`, `color` | Index (0, 1, 2...), made-up name, `#rrggbb` colour for the map. |
| `capital` | `[x, y]` cell. |
| `founded` | Year the realm begins. |
| `rise`, `plateau`, `decline` | Years spent growing, at full strength, and fading. `decline` is `null` if the realm never falls. |
| `fell` | Year the realm is gone, or `null`. |
| `reach_max` | How far the realm reaches at full strength, in travel cost. |
| `towns` | `{name, x, y, founded}`. A town exists from its `founded` year. |
| `cost` | A layer like the others (`data[i] / scale`): travel cost from the capital to cell `i`, or `-1` if the realm can never reach it. |

### Wars and wonders (optional, added on day 13)

`wars` and `wonders` may be missing in older files; treat a missing list as empty.

| `wars[]` field | Meaning |
|---|---|
| `name` | Made-up name, unique in the world. |
| `attacker`, `defender` | Realm ids. The two realms owned neighbouring cells shortly before. |
| `start`, `end` | Years. `end` may be after `end_year`; show no end event then. |
| `winner` | Realm id, or `null` for a stalemate. |

A war changes no borders.

| `wonders[]` field | Meaning |
|---|---|
| `name` | Unique in the world. |
| `realm` | Realm id that built it. |
| `x`, `y` | The capital or a town of that realm. |
| `year` | Year it was finished. |

### Languages (optional, added on day 14)

One entry per realm, in realm order. A missing list means no languages.

| Field | Meaning |
|---|---|
| `realm` | Realm id that speaks it. |
| `name` | Unique, made from the realm's name (`Aleunese`). |
| `parent` | Realm id whose language this grew out of, or `null` for a root language. A parent is always a realm founded no later than this one. |
| `shifts` | Sound changes from the parent, like `"k > ch"`. Empty for a root language. |
| `words` | Meaning to word: `sun, moon, star, river, sea, mountain, stone, fire, home, king, war, night`. |

A daughter's words are the parent's words with every shift applied once to each sound (digraphs `th`, `sh`, `ch` count as one sound), in order.

### Who owns a cell in a given year

1. `t = year - founded`. Power is 0 before founding.
2. Power rises from 0 to 1 over `rise` years (smoothstep: `t*t*(3-2*t)` of `t/rise`), stays 1 for `plateau` years, then falls to 0 over `decline` years (or stays 1 if `decline` is `null`).
3. `reach = power * reach_max`.
4. A realm covers a cell when `0 <= cost <= reach`.
5. If several realms cover it, the one with the smallest `cost / reach` owns it (ties go to the lower id). If none, nobody owns it.

The app works the owner out itself, so any year is available, with no snapshots in the file.

## Rules for changing the format

- New fields can be added any time.
- Renaming or removing a field means bumping `format_version`.
- The same seed and land fraction always produce a byte-identical file.
