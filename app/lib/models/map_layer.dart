/// The ways the map can be coloured.
enum MapLayer {
  biomes('Biomes'),
  relief('Relief'),
  climate('Climate'),
  rainfall('Rainfall');

  const MapLayer(this.label);

  final String label;
}
