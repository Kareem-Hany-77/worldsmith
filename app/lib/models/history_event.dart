enum EventKind { realmFounded, realmPeak, realmFell, townFounded }

/// One line of the chronicle: something that happened in a given year.
class HistoryEvent {
  const HistoryEvent({
    required this.year,
    required this.kind,
    required this.title,
    required this.realmId,
  });

  final int year;
  final EventKind kind;
  final String title;
  final int realmId;
}
