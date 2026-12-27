import 'biome_info.dart';

/// What the map painter knows about one output pixel. One instance is reused
/// for every pixel, so the fields are mutable.
class MapPixel {
  double elevation = 0;
  bool isLand = false;

  /// Distance from sea level, used to draw the coastline.
  double coastDistance = 0;

  /// 0 at the shore to 1 at the highest peak (land only).
  double height01 = 0;

  /// 0 at the shore to 1 at the deepest trench (water only).
  double depth01 = 0;

  double temperature = 0;
  double rainfall = 0;

  /// Elevation difference towards the light, for hillshading.
  double slope = 0;

  late BiomeInfo biome;
}
