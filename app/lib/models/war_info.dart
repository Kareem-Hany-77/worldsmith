/// A war between two realms. It changes no borders; it is part of the story.
class WarInfo {
  const WarInfo({
    required this.name,
    required this.attacker,
    required this.defender,
    required this.start,
    required this.end,
    required this.winner,
  });

  final String name;
  final int attacker;
  final int defender;
  final int start;
  final int end;

  /// A realm id, or null for a stalemate.
  final int? winner;

  factory WarInfo.fromJson(Map<String, dynamic> json) {
    return WarInfo(
      name: json['name'] as String,
      attacker: json['attacker'] as int,
      defender: json['defender'] as int,
      start: json['start'] as int,
      end: json['end'] as int,
      winner: json['winner'] as int?,
    );
  }

  bool activeAt(int year) => year >= start && year < end;
}
