import 'dart:math';

/// Makes a fresh seed such as "ember-482" for the dice button.
class SeedRoller {
  const SeedRoller();

  static const words = ['hello', 'ember', 'saltmarsh', 'ironwood', 'aurora', 'lantern', 'cairn', 'tidewater', 'hollow', 'sable'];

  String roll(Random random) {
    final word = words[random.nextInt(words.length)];
    return '$word-${100 + random.nextInt(900)}';
  }
}
