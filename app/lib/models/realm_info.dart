import 'dart:ui';

import 'town_info.dart';

/// One realm of the world's history: when it rises and falls, and the travel
/// cost from its capital to every cell. The ownership rule here mirrors
/// docs/world-format.md exactly.
class RealmInfo {
  const RealmInfo({
    required this.id,
    required this.name,
    required this.rgb,
    required this.capitalX,
    required this.capitalY,
    required this.founded,
    required this.rise,
    required this.plateau,
    required this.decline,
    required this.fell,
    required this.reachMax,
    required this.towns,
    required this.costScale,
    required this.cost,
  });

  final int id;
  final String name;

  /// 0xRRGGBB.
  final int rgb;
  final int capitalX;
  final int capitalY;
  final int founded;
  final int rise;
  final int plateau;
  final int? decline;
  final int? fell;
  final double reachMax;
  final List<TownInfo> towns;
  final int costScale;

  /// Flat y*width+x, already multiplied by [costScale]; -1 means out of reach.
  final List<int> cost;

  Color get color => Color(0xFF000000 | rgb);

  factory RealmInfo.fromJson(Map<String, dynamic> json) {
    final cost = json['cost'] as Map<String, dynamic>;
    final capital = (json['capital'] as List).cast<int>();
    return RealmInfo(
      id: json['id'] as int,
      name: json['name'] as String,
      rgb: _parseHex(json['color'] as String),
      capitalX: capital[0],
      capitalY: capital[1],
      founded: json['founded'] as int,
      rise: json['rise'] as int,
      plateau: json['plateau'] as int,
      decline: json['decline'] as int?,
      fell: json['fell'] as int?,
      reachMax: (json['reach_max'] as num).toDouble(),
      towns: (json['towns'] as List)
          .map((e) => TownInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      costScale: (cost['scale'] ?? 1) as int,
      cost: (cost['data'] as List).cast<int>(),
    );
  }

  static int _parseHex(String hex) => int.parse(hex.replaceFirst('#', ''), radix: 16);

  /// 0 before the realm exists, 1 at its height, 0 again after it falls.
  double powerAt(int year) {
    var t = (year - founded).toDouble();
    if (t <= 0) return 0;
    if (t < rise) return _smooth(t / rise);
    t -= rise;
    final d = decline;
    if (t < plateau || d == null) return 1;
    return 1 - _smooth((t - plateau) / d);
  }

  double reachAt(int year) => powerAt(year) * reachMax;

  /// True while the realm holds any land.
  bool aliveAt(int year) => powerAt(year) > 0;

  static double _smooth(double x) {
    final c = x < 0 ? 0.0 : (x > 1 ? 1.0 : x);
    return c * c * (3 - 2 * c);
  }
}
