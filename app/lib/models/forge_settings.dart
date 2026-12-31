import 'map_size.dart';

/// What the person chose on the New World screen.
class ForgeSettings {
  const ForgeSettings({this.seed = 'hello', this.landPercent = 40, this.size = MapSize.medium});

  static const minLand = 15;
  static const maxLand = 60;

  final String seed;
  final int landPercent;
  final MapSize size;

  ForgeSettings copyWith({String? seed, int? landPercent, MapSize? size}) {
    return ForgeSettings(
      seed: seed ?? this.seed,
      landPercent: (landPercent ?? this.landPercent).clamp(minLand, maxLand).toInt(),
      size: size ?? this.size,
    );
  }
}
