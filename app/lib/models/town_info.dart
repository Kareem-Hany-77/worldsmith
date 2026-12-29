/// A town founded by a realm.
class TownInfo {
  const TownInfo({required this.name, required this.x, required this.y, required this.founded});

  final String name;
  final int x;
  final int y;
  final int founded;

  factory TownInfo.fromJson(Map<String, dynamic> json) {
    return TownInfo(
      name: json['name'] as String,
      x: json['x'] as int,
      y: json['y'] as int,
      founded: json['founded'] as int,
    );
  }
}
