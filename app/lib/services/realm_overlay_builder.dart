import 'dart:async';
import 'dart:ui' as ui;

import '../models/world_data.dart';
import 'overlay_pixels.dart';
import 'territory_service.dart';

/// Builds the territory picture for one year: one pixel per world cell.
class RealmOverlayBuilder {
  const RealmOverlayBuilder({
    this.territory = const TerritoryService(),
    this.pixels = const OverlayPixels(),
  });

  final TerritoryService territory;
  final OverlayPixels pixels;

  Future<ui.Image> build(WorldData world, int year) {
    final owners = territory.ownersAt(world, year);
    final bytes = pixels.build(world, owners);
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(bytes, world.width, world.height, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }
}
