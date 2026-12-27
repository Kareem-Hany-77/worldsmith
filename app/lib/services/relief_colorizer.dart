import '../models/map_pixel.dart';
import 'layer_colorizer.dart';
import 'map_ramps.dart';

/// Land coloured by height, sea by depth.
class ReliefColorizer extends LayerColorizer {
  const ReliefColorizer();

  @override
  int landColor(MapPixel p) => MapRamps.relief.at(p.height01);

  @override
  int waterColor(MapPixel p) => MapRamps.ocean.at(p.depth01);
}
