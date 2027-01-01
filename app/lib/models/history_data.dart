import 'language_info.dart';
import 'realm_info.dart';
import 'war_info.dart';
import 'wonder_info.dart';

/// The realms of a world and the span of years they live in (world.json v2).
class HistoryData {
  const HistoryData({
    required this.startYear,
    required this.endYear,
    required this.realms,
    this.wars = const [],
    this.wonders = const [],
    this.languages = const [],
  });

  static const HistoryData empty = HistoryData(startYear: 0, endYear: 0, realms: []);

  final int startYear;
  final int endYear;
  final List<RealmInfo> realms;

  /// Optional in world.json: older files have neither wars nor wonders.
  final List<WarInfo> wars;
  final List<WonderInfo> wonders;
  final List<LanguageInfo> languages;

  bool get isEmpty => realms.isEmpty;

  factory HistoryData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    return HistoryData(
      startYear: json['start_year'] as int,
      endYear: json['end_year'] as int,
      realms: (json['realms'] as List)
          .map((e) => RealmInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      wars: ((json['wars'] as List?) ?? const [])
          .map((e) => WarInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      wonders: ((json['wonders'] as List?) ?? const [])
          .map((e) => WonderInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      languages: ((json['languages'] as List?) ?? const [])
          .map((e) => LanguageInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  LanguageInfo? languageOf(int realmId) {
    for (final l in languages) {
      if (l.realm == realmId) return l;
    }
    return null;
  }

  RealmInfo? realmById(int id) {
    for (final r in realms) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Realms that hold any land in [year].
  List<RealmInfo> aliveAt(int year) => [for (final r in realms) if (r.aliveAt(year)) r];

  /// Wars being fought in [year].
  int warCountAt(int year) => wars.where((w) => w.activeAt(year)).length;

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
