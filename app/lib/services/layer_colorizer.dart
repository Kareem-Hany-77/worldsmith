import '../models/map_layer.dart';
import '../models/map_pixel.dart';
import 'biome_colorizer.dart';
import 'climate_colorizer.dart';
import 'rain_colorizer.dart';
import 'relief_colorizer.dart';

/// Chooses the base colour of a map pixel for one layer. Packed 0xRRGGBB.
/// Hillshading, the coastline ink and night tint are added afterwards.
abstract class LayerColorizer {
  const LayerColorizer();

  int landColor(MapPixel p);
  int waterColor(MapPixel p);

  factory LayerColorizer.forLayer(MapLayer layer) {
    switch (layer) {
      case MapLayer.biomes:
        return const BiomeColorizer();
      case MapLayer.relief:
        return const ReliefColorizer();
      case MapLayer.climate:
        return const ClimateColorizer();
      case MapLayer.rainfall:
        return const RainColorizer();
    }
  }
}
