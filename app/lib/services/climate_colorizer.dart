import '../models/map_pixel.dart';
import 'color_ramp.dart';
import 'layer_colorizer.dart';
import 'map_ramps.dart';

/// Land coloured by temperature; the sea is muted so land stands out.
class ClimateColorizer extends LayerColorizer {
  const ClimateColorizer();

  static const _mute = 0x1E2A32;

  @override
  int landColor(MapPixel p) {
    const lo = MapRamps.temperatureMin;
    const hi = MapRamps.temperatureMax;
    return MapRamps.temperature.at((p.temperature - lo) / (hi - lo));
  }

  @override
  int waterColor(MapPixel p) => mixRgb(MapRamps.ocean.at(p.depth01), _mute, 0.5);
}
