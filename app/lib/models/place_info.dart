import 'gauge_reading.dart';

/// What the place sheet shows for a tapped cell.
class PlaceInfo {
  const PlaceInfo({
    required this.title,
    required this.kind,
    required this.coordinates,
    required this.blurb,
    required this.gauges,
  });

  final String title;
  final String kind;
  final String coordinates;
  final String blurb;
  final List<GaugeReading> gauges;
}
