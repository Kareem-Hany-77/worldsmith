import '../services/color_ramp.dart';

/// The gradient strip drawn under a map layer's name.
class LayerLegend {
  const LayerLegend({required this.ramp, required this.left, required this.right});

  final ColorRamp ramp;
  final String left;
  final String right;
}
