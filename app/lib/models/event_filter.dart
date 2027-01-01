import 'history_event.dart';

/// The filter chips of the chronicle.
enum EventFilter {
  all('All'),
  realm('Realm'),
  war('War'),
  wonder('Wonder'),
  tongue('Tongue'),
  town('Town'),
  fall('Fall');

  const EventFilter(this.label);

  final String label;

  bool matches(EventKind kind) => this == all || kind.group == label;
}
