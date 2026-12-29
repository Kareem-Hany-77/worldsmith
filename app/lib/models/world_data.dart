import 'biome_info.dart';
import 'history_data.dart';
import 'landmass_info.dart';
import 'world_layer.dart';

/// Everything the app knows about a generated world (world.json, format v1 or v2).
class WorldData {
  WorldData({
    required this.seed,
    required this.width,
    required this.height,
    required this.seaLevel,
    required this.landFraction,
    required this.elevation,
    required this.temperature,
    required this.rainfall,
    required this.biomeCells,
    required this.biomes,
    required this.landmasses,
    this.history = HistoryData.empty,
  });

  final String seed;
  final int width;
  final int height;
  final double seaLevel;
  final double landFraction;
  final WorldLayer elevation;
  final WorldLayer temperature;
  final WorldLayer rainfall;
  final WorldLayer biomeCells;
  final List<BiomeInfo> biomes;
  final List<LandmassInfo> landmasses;

  /// Realms and their years; empty for a v1 world.json.
  final HistoryData history;

  late final Map<int, BiomeInfo> _biomeById = {for (final b in biomes) b.id: b};

  factory WorldData.fromJson(Map<String, dynamic> json) {
    final layers = json['layers'] as Map<String, dynamic>;
    final biomeLayer = layers['biomes'] as Map<String, dynamic>;
    return WorldData(
      seed: json['seed'].toString(),
      width: json['width'] as int,
      height: json['height'] as int,
      seaLevel: (json['sea_level'] as num).toDouble(),
      landFraction: (json['land_fraction'] as num).toDouble(),
      elevation: WorldLayer.fromJson(layers['elevation']),
      temperature: WorldLayer.fromJson(layers['temperature']),
      rainfall: WorldLayer.fromJson(layers['rainfall']),
      biomeCells: WorldLayer.fromJson(biomeLayer),
      biomes: (biomeLayer['legend'] as List)
          .map((e) => BiomeInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      landmasses: (json['landmasses'] as List)
          .map((e) => LandmassInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      history: HistoryData.fromJson(json['history'] as Map<String, dynamic>?),
    );
  }

  int indexOf(int x, int y) => y * width + x;

  BiomeInfo biomeAt(int x, int y) => _biomeById[biomeCells.data[indexOf(x, y)]]!;

  /// Elevation from 0 to 1 (sea level is [seaLevel]).
  double elevationAt(int x, int y) => elevation.valueAt(indexOf(x, y));

  double temperatureAt(int x, int y) => temperature.valueAt(indexOf(x, y));

  double rainfallAt(int x, int y) => rainfall.valueAt(indexOf(x, y));
}
