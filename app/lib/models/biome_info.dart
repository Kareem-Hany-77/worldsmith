import 'dart:ui';

/// One entry of the biome legend in world.json.
class BiomeInfo {
  const BiomeInfo({
    required this.id,
    required this.key,
    required this.label,
    required this.isWater,
    required this.color,
    required this.r,
    required this.g,
    required this.b,
  });

  final int id;
  final String key;
  final String label;
  final bool isWater;
  final Color color;

  /// The same colour as 0-255 channels, for pixel work.
  final int r;
  final int g;
  final int b;

  factory BiomeInfo.fromJson(Map<String, dynamic> json) {
    final rgb = (json['color'] as List).cast<int>();
    return BiomeInfo(
      id: json['id'] as int,
      key: json['key'] as String,
      label: json['label'] as String,
      isWater: json['water'] as bool,
      color: Color.fromARGB(255, rgb[0], rgb[1], rgb[2]),
      r: rgb[0],
      g: rgb[1],
      b: rgb[2],
    );
  }
}
