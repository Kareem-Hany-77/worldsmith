import 'dart:ui';

import '../models/cell_position.dart';
import '../models/gauge_reading.dart';
import '../models/place_info.dart';
import '../models/world_data.dart';
import 'biome_blurbs.dart';
import 'map_ramps.dart';
import 'territory_service.dart';

/// Turns a tapped cell into the facts shown in the place sheet.
class PlaceInspector {
  const PlaceInspector();

  static const maxHeightMetres = 5200.0;
  static const maxDepthMetres = 4000.0;

  /// With a [year], and a world that has a history, also says who rules the
  /// place that year.
  PlaceInfo inspect(WorldData world, CellPosition cell, {int? year}) {
    final x = cell.x;
    final y = cell.y;
    final biome = world.biomeAt(x, y);
    final e = world.elevationAt(x, y);
    final sea = world.seaLevel;
    final temp = world.temperatureAt(x, y);
    final rain = world.rainfallAt(x, y);

    final isLand = !biome.isWater;
    final unit = isLand ? (e - sea) / (1 - sea) : (sea - e) / sea;
    final double metres = (unit < 0 ? 0.0 : unit) * (isLand ? maxHeightMetres : maxDepthMetres);

    String? ownerName;
    int? ownerRgb;
    String? languageName;
    String? languageWord;
    if (year != null && isLand && !world.history.isEmpty) {
      final id = const TerritoryService().ownerAt(world.history, world.width, x, y, year);
      final realm = world.history.realmById(id);
      ownerName = realm?.name ?? 'Unclaimed';
      ownerRgb = realm?.rgb;
      final lang = realm == null ? null : world.history.languageOf(realm.id);
      if (lang != null) {
        languageName = lang.name;
        final sun = lang.words['sun'];
        languageWord = sun == null ? null : 'sun = $sun';
      }
    }

    return PlaceInfo(
      title: biome.label,
      kind: isLand ? 'Land' : 'Water',
      coordinates: _coordinates(world, x, y),
      blurb: biomeBlurbs[biome.key] ?? '',
      ownerName: ownerName,
      ownerRgb: ownerRgb,
      languageName: languageName,
      languageWord: languageWord,
      gauges: [
        GaugeReading(
          label: 'Temperature',
          valueText: '${temp.toStringAsFixed(1)}\u00b0C',
          fraction: _fraction(temp, MapRamps.temperatureMin, MapRamps.temperatureMax),
          color: const Color(0xFFC0503A),
        ),
        GaugeReading(
          label: 'Rainfall',
          valueText: '${formatThousands(rain.round())} mm',
          fraction: _fraction(rain, 0, MapRamps.rainfallMax),
          color: const Color(0xFF2E7A9A),
        ),
        GaugeReading(
          label: isLand ? 'Elevation' : 'Depth',
          valueText: '${formatThousands(metres.round())} m',
          fraction: _fraction(metres, 0, isLand ? maxHeightMetres : maxDepthMetres),
          color: const Color(0xFFB8862C),
        ),
      ],
    );
  }

  /// Latitude and longitude of a cell's centre, such as "34\u00b0N 12\u00b0E".
  String _coordinates(WorldData world, int x, int y) {
    final lat = 90 - (y + 0.5) / world.height * 180;
    final lon = (x + 0.5) / world.width * 360 - 180;
    final ns = lat >= 0 ? 'N' : 'S';
    final ew = lon >= 0 ? 'E' : 'W';
    return '${lat.abs().round()}\u00b0$ns ${lon.abs().round()}\u00b0$ew';
  }

  double _fraction(double v, double lo, double hi) {
    final f = (v - lo) / (hi - lo);
    return f < 0.03 ? 0.03 : (f > 1 ? 1 : f);
  }
}

/// 3120 becomes "3,120".
String formatThousands(int n) {
  final s = n.abs().toString();
  final buffer = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
    buffer.write(s[i]);
  }
  return buffer.toString();
}
