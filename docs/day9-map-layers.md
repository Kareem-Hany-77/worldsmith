# Day 9 - atlas map, layers and inspect

- Smooth coastlines: land/water is decided from bilinear elevation, not per cell, so the 128x64 grid no longer looks blocky. An ink band follows the coast.
- Four layers: Biomes, Relief, Climate, Rainfall (one small colorizer class each).
- Tap the map to inspect a cell: biome, coordinates, temperature, rainfall, height or depth.
- Zoom buttons and pinch share one MapViewController.
- Wide windows get a side panel; phones get one scrolling column.
