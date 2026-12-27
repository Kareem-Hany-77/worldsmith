import 'dart:ui';

/// One bar in the place sheet, such as temperature or rainfall.
class GaugeReading {
  const GaugeReading({
    required this.label,
    required this.valueText,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String valueText;

  /// How full the bar is, 0 to 1.
  final double fraction;
  final Color color;
}
