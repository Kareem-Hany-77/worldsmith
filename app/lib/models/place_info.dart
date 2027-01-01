import 'gauge_reading.dart';

/// What the place sheet shows for a tapped cell.
class PlaceInfo {
  const PlaceInfo({
    required this.title,
    required this.kind,
    required this.coordinates,
    required this.blurb,
    required this.gauges,
    this.ownerName,
    this.ownerRgb,
    this.languageName,
    this.languageWord,
  });

  final String title;
  final String kind;
  final String coordinates;
  final String blurb;
  final List<GaugeReading> gauges;

  /// Who rules the place in the year on the timeline (null if not asked).
  final String? ownerName;
  final int? ownerRgb;

  /// The tongue spoken here and one of its words, like "sun = nunshif".
  final String? languageName;
  final String? languageWord;
}
