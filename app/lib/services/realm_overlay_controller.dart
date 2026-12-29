import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import '../models/world_data.dart';
import 'realm_overlay_builder.dart';

/// Keeps the territory picture up to date while the year moves. If the year
/// changes faster than pictures can be built, only the newest request wins.
class RealmOverlayController {
  RealmOverlayController({this.builder = const RealmOverlayBuilder()});

  final RealmOverlayBuilder builder;
  final ValueNotifier<ui.Image?> image = ValueNotifier<ui.Image?>(null);

  bool _busy = false;
  int? _wantedYear;
  WorldData? _world;
  bool _disposed = false;

  void show(WorldData world, int year) {
    _world = world;
    _wantedYear = year;
    if (!_busy) _drain();
  }

  Future<void> _drain() async {
    _busy = true;
    while (_wantedYear != null && !_disposed) {
      final year = _wantedYear!;
      _wantedYear = null;
      final next = await builder.build(_world!, year);
      if (_disposed) break;
      // The old picture is left for the garbage collector: it may still be on
      // screen for one more frame.
      image.value = next;
    }
    _busy = false;
  }

  void dispose() {
    _disposed = true;
    image.dispose();
  }
}
