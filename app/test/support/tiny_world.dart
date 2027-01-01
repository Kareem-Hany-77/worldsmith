import 'package:app/models/world_data.dart';
import 'package:app/services/world_loader.dart';

/// A 2x2 world used by several tests. Sea level is 0.5. One realm, Testland,
/// has its capital at (1,0) and reaches (1,1) once it is at full strength.
///
///   (0,0) deep ocean  e=0.1   (1,0) temperate forest e=0.8
///   (0,1) deep ocean  e=0.3   (1,1) temperate forest e=0.6
///
/// With [withLanguage], Testland also speaks Testic, where "sun" is "sol".
WorldData tinyWorld({bool withLanguage = false}) {
  final text = withLanguage
      ? _json.replaceFirst(
          '"history": {',
          '"history": {"languages": [{"realm": 0, "name": "Testic", "parent": null, "shifts": [], "words": {"sun": "sol"}}],',
        )
      : _json;
  return const WorldLoader().parse(text);
}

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
  "landmasses": [{"size": 2, "is_continent": false, "center": [1.0, 0.5]}],
  "history": {
    "start_year": 0, "end_year": 400,
    "realms": [{
      "id": 0, "name": "Testland", "color": "#a63d2f", "capital": [1, 0],
      "founded": 0, "rise": 100, "plateau": 100, "decline": null, "fell": null,
      "reach_max": 2.0,
      "towns": [{"name": "Hearth", "x": 1, "y": 1, "founded": 60}],
      "cost": {"scale": 10, "data": [-1, 0, -1, 12]}
    }]
  }
}
''';
