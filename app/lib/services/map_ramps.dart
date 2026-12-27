import '../models/layer_legend.dart';
import '../models/map_layer.dart';
import 'color_ramp.dart';

/// The colour gradients used by the map layers.
class MapRamps {
  const MapRamps._();

  /// Land height: lowland green through brown highlands to snowy peaks.
  static const relief = ColorRamp([
    RampStop(0.00, 168, 184, 120),
    RampStop(0.15, 196, 190, 126),
    RampStop(0.40, 190, 160, 100),
    RampStop(0.65, 150, 118, 84),
    RampStop(0.85, 128, 104, 92),
    RampStop(1.00, 236, 230, 222),
  ]);

  /// Air temperature, from -30 to 35 degrees C.
  static const temperature = ColorRamp([
    RampStop(0.0, 95, 45, 160),
    RampStop(0.2, 50, 110, 220),
    RampStop(0.4, 110, 200, 220),
    RampStop(0.6, 170, 215, 90),
    RampStop(0.8, 240, 175, 50),
    RampStop(1.0, 200, 40, 40),
  ]);

  /// Yearly rainfall, dry sand to wet deep blue.
  static const rainfall = ColorRamp([
    RampStop(0.0, 225, 200, 140),
    RampStop(0.2, 215, 185, 110),
    RampStop(0.4, 170, 200, 100),
    RampStop(0.6, 70, 160, 80),
    RampStop(0.8, 30, 120, 120),
    RampStop(1.0, 25, 60, 150),
  ]);

  /// Sea depth: pale shallows to dark deep water.
  static const ocean = ColorRamp([
    RampStop(0.00, 124, 176, 190),
    RampStop(0.35, 42, 108, 156),
    RampStop(1.00, 18, 48, 100),
  ]);

  static const temperatureMin = -30.0;
  static const temperatureMax = 35.0;
  static const rainfallMax = 3000.0;

  static LayerLegend? legendFor(MapLayer layer) {
    switch (layer) {
      case MapLayer.biomes:
        return null;
      case MapLayer.relief:
        return const LayerLegend(ramp: relief, left: 'Lowland', right: 'Peaks');
      case MapLayer.climate:
        return const LayerLegend(ramp: temperature, left: '-30\u00b0', right: '35\u00b0C');
      case MapLayer.rainfall:
        return const LayerLegend(ramp: rainfall, left: 'Dry', right: 'Wet');
    }
  }
}
