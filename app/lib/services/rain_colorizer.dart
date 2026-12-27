import '../models/map_pixel.dart';
import 'color_ramp.dart';
import 'layer_colorizer.dart';
import 'map_ramps.dart';

/// Land coloured by yearly rainfall; the sea is muted.
class RainColorizer extends LayerColorizer {
  const RainColorizer();

  static const _mute = 0x1E2A32;

  @override
  int landColor(MapPixel p) => MapRamps.rainfall.at(p.rainfall / MapRamps.rainfallMax);

  @override
  int waterColor(MapPixel p) => mixRgb(MapRamps.ocean.at(p.depth01), _mute, 0.5);
}
