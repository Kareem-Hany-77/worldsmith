/// A flat, row-major grid of integers (index = y * width + x) with the
/// scale the engine used to turn floats into ints.
class WorldLayer {
  const WorldLayer({required this.scale, required this.data});

  final int scale;
  final List<int> data;

  factory WorldLayer.fromJson(Map<String, dynamic> json) {
    return WorldLayer(
      scale: (json['scale'] ?? 1) as int,
      data: (json['data'] as List).cast<int>(),
    );
  }

  /// The real value at [index] (raw / scale).
  double valueAt(int index) => data[index] / scale;
}
