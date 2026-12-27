import '../models/map_pixel.dart';
import 'color_ramp.dart';
import 'layer_colorizer.dart';
import 'map_ramps.dart';

/// Each biome in its own colour, softened towards parchment; the sea is shaded
/// by depth.
class BiomeColorizer extends LayerColorizer {
  const BiomeColorizer();

  static const _parchment = 0xD6C496;

  @override
  int landColor(MapPixel p) {
    final rgb = packRgb(p.biome.r, p.biome.g, p.biome.b);
    return mixRgb(rgb, _parchment, 0.14);
  }

  @override
  int waterColor(MapPixel p) {
    if (p.biome.key == 'sea_ice') {
      return packRgb(p.biome.r, p.biome.g, p.biome.b);
    }
    return MapRamps.ocean.at(p.depth01);
  }
}
