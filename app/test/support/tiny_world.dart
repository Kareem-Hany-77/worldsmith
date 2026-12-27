import 'package:app/models/world_data.dart';
import 'package:app/services/world_loader.dart';

/// A 2x2 world used by several tests. Sea level is 0.5.
///
///   (0,0) deep ocean  e=0.1   (1,0) temperate forest e=0.8
///   (0,1) deep ocean  e=0.3   (1,1) temperate forest e=0.6
WorldData tinyWorld() => const WorldLoader().parse(_json);

const _json = '''
{
  "format_version": 1, "seed": "tiny", "width": 2, "height": 2,
  "wraps_horizontally": true, "sea_level": 0.5, "land_fraction": 0.5,
  "layers": {
    "elevation": {"scale": 1000, "data": [100, 800, 300, 600]},
    "temperature": {"scale": 10, "data": [-50, 250, 100, 0]},
    "rainfall": {"scale": 1, "data": [0, 1200, 400, 800]},
    "terrain": {"legend": [], "data": [0, 3, 1, 3]},
    "biomes": {
      "legend": [
        {"id": 0, "key": "deep_ocean", "label": "Deep Ocean", "water": true, "color": [18, 48, 110]},
        {"id": 7, "key": "temperate_forest", "label": "Temperate Forest", "water": false, "color": [60, 145, 70]}
      ],
      "data": [0, 7, 0, 7]
    }
  },
  "landmasses": [{"size": 2, "is_continent": false, "center": [1.0, 0.5]}]
}
''';
