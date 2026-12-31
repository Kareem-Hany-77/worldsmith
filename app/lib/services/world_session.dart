import 'package:flutter/foundation.dart';

import '../models/history_event.dart';
import '../models/world_data.dart';
import 'event_builder.dart';
import 'timeline_controller.dart';
import 'world_loader.dart';

/// The world the app is showing, with its timeline and chronicle. Every screen
/// reads from here, so opening a new world updates all of them at once.
class WorldSession extends ChangeNotifier {
  WorldSession({this.loader = const WorldLoader(), this.startYear = 1240});

  final WorldLoader loader;
  final int startYear;

  /// Shared by every world: it is reset, not replaced, when a world opens.
  final TimelineController timeline = TimelineController(minYear: 0, maxYear: 0);

  WorldData? _world;
  String? _error;
  List<HistoryEvent> _events = const [];
  int _revision = 0;

  WorldData? get world => _world;
  String? get error => _error;
  List<HistoryEvent> get events => _events;

  /// Goes up by one every time a different world is opened.
  int get revision => _revision;

  Future<void> loadSample() async {
    try {
      open(await loader.loadAsset());
    } catch (e) {
      _error = 'Could not read the world: $e';
      notifyListeners();
    }
  }

  /// Opens a world from world.json text. Throws if the text is not a world.
  void openText(String text) => open(loader.parse(text));

  void open(WorldData world) {
    final history = world.history;
    timeline.reset(
      minYear: history.isEmpty ? 0 : history.startYear,
      maxYear: history.isEmpty ? 0 : history.endYear,
      startYear: startYear,
    );
    _world = world;
    _error = null;
    _events = const EventBuilder().build(history);
    _revision++;
    notifyListeners();
  }

  @override
  void dispose() {
    timeline.dispose();
    super.dispose();
  }
}
