/// The tongue of one realm: its name, where it came from and a few words.
class LanguageInfo {
  const LanguageInfo({
    required this.realm,
    required this.name,
    required this.parent,
    required this.shifts,
    required this.words,
  });

  final int realm;
  final String name;

  /// The realm whose language this grew out of, or null for a root language.
  final int? parent;

  /// Sound changes from the parent, such as "k > ch".
  final List<String> shifts;
  final Map<String, String> words;

  factory LanguageInfo.fromJson(Map<String, dynamic> json) {
    return LanguageInfo(
      realm: json['realm'] as int,
      name: json['name'] as String,
      parent: json['parent'] as int?,
      shifts: ((json['shifts'] as List?) ?? const []).cast<String>(),
      words: ((json['words'] as Map?) ?? const {}).cast<String, String>(),
    );
  }
}
