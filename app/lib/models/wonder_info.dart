/// A great building raised by a realm.
class WonderInfo {
  const WonderInfo({required this.name, required this.realm, required this.x, required this.y, required this.year});

  final String name;
  final int realm;
  final int x;
  final int y;
  final int year;

  factory WonderInfo.fromJson(Map<String, dynamic> json) {
    return WonderInfo(
      name: json['name'] as String,
      realm: json['realm'] as int,
      x: json['x'] as int,
      y: json['y'] as int,
      year: json['year'] as int,
    );
  }
}
