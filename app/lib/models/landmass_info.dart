/// A connected piece of land found by the engine.
class LandmassInfo {
  const LandmassInfo({
    required this.size,
    required this.isContinent,
    required this.centerX,
    required this.centerY,
  });

  final int size;
  final bool isContinent;
  final double centerX;
  final double centerY;

  factory LandmassInfo.fromJson(Map<String, dynamic> json) {
    final center = (json['center'] as List).cast<num>();
    return LandmassInfo(
      size: json['size'] as int,
      isContinent: json['is_continent'] as bool,
      centerX: center[0].toDouble(),
      centerY: center[1].toDouble(),
    );
  }
}
