import 'realm_info.dart';

/// The realms of a world and the span of years they live in (world.json v2).
class HistoryData {
  const HistoryData({required this.startYear, required this.endYear, required this.realms});

  static const HistoryData empty = HistoryData(startYear: 0, endYear: 0, realms: []);

  final int startYear;
  final int endYear;
  final List<RealmInfo> realms;

  bool get isEmpty => realms.isEmpty;

  factory HistoryData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    return HistoryData(
      startYear: json['start_year'] as int,
      endYear: json['end_year'] as int,
      realms: (json['realms'] as List)
          .map((e) => RealmInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  RealmInfo? realmById(int id) {
    for (final r in realms) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Realms that hold any land in [year].
  List<RealmInfo> aliveAt(int year) => [for (final r in realms) if (r.aliveAt(year)) r];

  /// How many towns of living realms exist in [year].
  int townCountAt(int year) {
    var n = 0;
    for (final r in aliveAt(year)) {
      for (final t in r.towns) {
        if (t.founded <= year) n++;
      }
    }
    return n;
  }
}
