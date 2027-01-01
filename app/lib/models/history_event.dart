/// What kind of thing happened. [group] is the word shown on the card and used
/// by the chronicle filters.
enum EventKind {
  realmFounded('Realm'),
  realmPeak('Realm'),
  realmFell('Fall'),
  townFounded('Town'),
  warStarted('War'),
  warEnded('War'),
  wonderBuilt('Wonder'),
  languageBorn('Tongue');

  const EventKind(this.group);

  final String group;
}

/// One entry of the chronicle: something that happened in a given year, and
/// where on the map it happened.
class HistoryEvent {
  const HistoryEvent({
    required this.year,
    required this.kind,
    required this.title,
    required this.body,
    required this.realmId,
    required this.x,
    required this.y,
  });

  final int year;
  final EventKind kind;
  final String title;
  final String body;
  final int realmId;

  /// The map cell of the event (a capital or a town).
  final int x;
  final int y;
}
