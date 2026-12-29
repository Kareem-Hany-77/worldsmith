/// The named ages of the timeline, one per 250 years.
class EraNames {
  const EraNames._();

  static const _ages = [
    'Age of Hearths',
    'Age of Rising Realms',
    'Age of Crowns',
    'Age of Rivals',
    'Age of Empires',
    'Age of Ruin',
    'Age of Rebirth',
    'Age of Lanterns',
  ];

  static const span = 250;

  /// The age that [year] falls in. Anything past the last age is the present.
  static String of(int year) {
    final i = year < 0 ? 0 : year ~/ span;
    return i < _ages.length ? _ages[i] : 'Present Day';
  }
}
