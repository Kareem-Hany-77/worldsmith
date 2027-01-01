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

## Day 8
- Started the Flutter app. Folders: models, services, screens, widgets. The day and night atlas palettes live in one model and reach every widget through `context.palette`.
- The first map was blocky pixels. Picked the app icon (compass, parchment fading into night) and the name, Worldsmith.

## Day 9
- Smooth atlas map: land or water is decided from smoothed elevation instead of per cell, with an ink coastline, hillshading and a depth-shaded sea.
- Four layers (Biomes, Relief, Climate, Rainfall), zoom buttons, and tap-to-inspect with a place sheet. Wide windows get a side panel.

## Day 10
- The engine gets realms. First a habitability map: biome, steepness and the coast decide how good each cell is to live on.
- The best spots become capitals, spread apart. Each realm has a name, a founding year and a life: rise, plateau, then maybe a fall.
- Territory is not stored per year. Each realm has a travel-cost field from its capital; in any year it owns the cells within its current reach. Rival claims go to the realm the cell is closest to, relative to reach. That keeps the file small and lets the app show any year.
- Each realm gets three towns that appear as its reach grows.
- `world.json` is now version 2 and carries a `history` block. `python main.py preview hello 0.4 --year 1200` draws the realms for that year.

## Day 11
- The app now reads the `history` block and draws the realms. Each realm is a soft colour wash over its land, with a darker ring on the cells at a border. The wash is cut to the smooth coastline so it never spills into the sea.
- Capitals are marked with a gold dot and the realm's name; towns appear as small dots and get their names once you zoom in. Labels keep their size on screen however far you zoom.
- A timeline card sits under the map: play and pause, a slider from year 0 to 2000, and the latest event ("Year 340: Karvos falls"). Touching the slider pauses playback. Each year gets its own age name (Age of Hearths ... Age of Lanterns).
- The ownership rule is copied from the engine exactly (see `docs/world-format.md`). Tests check that a realm grows to cover a farther cell as the years pass.
- Tapping land now also tells you who rules it that year. A new Realms chip turns the colours and labels on and off.
- Old `world.json` files without history still open: the timeline and the realm layers simply do not show.

## Day 12
- The app has three tabs now: Atlas, Chronicle and New World, with a bottom bar. One `WorldSession` holds the open world, its timeline and its events, so every tab shows the same world.
- Chronicle: every founding, peak, fall and town of the world in year order, with All / Realm / Town / Fall filters. "See on the map" jumps to that year, selects the place and zooms to it.
- New World: pick a seed (or roll one), the land share and the map size. The screen writes the engine command for you to copy and run, then opens the `world.json` it made. The app never starts Python itself, so Flutter and the engine still only meet through the file.
- Engine: `python main.py export <seed> <land> --size small|medium|large` (96x48, 128x64, 256x128).

## Day 13
- The engine tells stories now. Two realms that touch (their owned cells are neighbours) may go to war: 75% of touching pairs do, starting 5 to 60 years after first contact, lasting 3 to 14 years, and sometimes a second war 40 to 120 years later. The winner is drawn in proportion to each realm's power, with a 12% chance of stalemate.
- Wars change no borders. Ownership still depends only on reach, so the app and the engine cannot disagree about who holds a cell.
- Realms near their height may raise a wonder (The Glass Lighthouse, The Great Library...) in the capital or a town, never after the realm has fallen.
- Every random choice sits on its own seeded stream per pair or realm, so adding wars did not change a single realm, town or layer of the sample world.
- Contact is found without scanning every cell of every year: each realm keeps its cells sorted by cost, so its reach is a prefix. A test checks this against the real ownership rule.
- `world.json` stays version 2: `history` gains optional `wars` and `wonders`. In the app the Chronicle gets War and Wonder filters, the timeline shows war starts and ends, and the year banner counts wars in progress.

## Day 14
- Every realm now speaks a language. The first realm founded, and some later ones, start a new family with their own sounds (8 to 11 consonants, 3 to 5 vowels, a syllable shape) and twelve words: sun, moon, star, river, sea, mountain, stone, fire, home, king, war, night.
- A realm founded near an older one usually (65%) speaks a daughter of its language: the same words after three sound changes such as `k > ch` or `o > u`. The result is a family tree across the map, and you can see which tongues are cousins.
- Sound changes work on whole sounds, once each, so `t > th` followed by `h > x` does not turn `th` into `tx`. If two words end up equal, one gets a doubled last letter.
- Like wars, languages use their own random stream per realm: the realms, borders, wars and layers of the sample world are unchanged.
- `world.json` gets an optional `languages` list. The app shows "Speaks Karmiaran - sun = nunshif" when you tap land, and the Chronicle has a Tongue filter with an event when each language is born.
