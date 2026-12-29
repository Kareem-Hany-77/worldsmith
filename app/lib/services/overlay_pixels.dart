import 'dart:typed_data';

import '../models/history_data.dart';
import '../models/world_data.dart';

/// Turns a list of cell owners into RGBA pixels (one per world cell): a soft
/// colour wash for each realm and a darker ring on cells at a border.
///
/// Sea cells next to land borrow the land's colour so that, when the picture
/// is stretched smooth and then cut to the coastline, the wash reaches the
/// shore instead of fading out before it.
class OverlayPixels {
  const OverlayPixels();

  static const fillAlpha = 120;
  static const borderAlpha = 215;
  static const borderDarkness = 0.55;

  Uint8List build(WorldData world, Int16List owners) {
    final w = world.width;
    final h = world.height;
    final bytes = Uint8List(w * h * 4);
    final history = world.history;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final isLand = !world.biomeAt(x, y).isWater;
        var owner = owners[i];
        var border = false;
        if (isLand && owner >= 0) {
          border = _isBorder(world, owners, x, y, owner);
        } else if (!isLand) {
          owner = _landNeighbourOwner(world, owners, x, y);
        }
        if (owner < 0) continue;
        _write(bytes, i, history, owner, border);
      }
    }
    return bytes;
  }

  bool _isBorder(WorldData world, Int16List owners, int x, int y, int owner) {
    final w = world.width;
    final h = world.height;
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final ny = y + dy;
      if (ny < 0 || ny >= h) continue;
      final nx = (x + dx + w) % w;
      if (world.biomeAt(nx, ny).isWater) continue;
      if (owners[ny * w + nx] != owner) return true;
    }
    return false;
  }

  int _landNeighbourOwner(WorldData world, Int16List owners, int x, int y) {
    final w = world.width;
    final h = world.height;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final ny = y + dy;
        if (ny < 0 || ny >= h) continue;
        final nx = (x + dx + w) % w;
        if (world.biomeAt(nx, ny).isWater) continue;
        final o = owners[ny * w + nx];
        if (o >= 0) return o;
      }
    }
    return -1;
  }

  void _write(Uint8List bytes, int cell, HistoryData history, int owner, bool border) {
    final realm = history.realmById(owner);
    if (realm == null) return;
    final k = border ? borderDarkness : 1.0;
    final a = border ? borderAlpha : fillAlpha;
    final r = (((realm.rgb >> 16) & 255) * k).round();
    final g = (((realm.rgb >> 8) & 255) * k).round();
    final b = ((realm.rgb & 255) * k).round();
    final i = cell * 4;
    // Premultiplied alpha, as the engine of Flutter expects.
    bytes[i] = r * a ~/ 255;
    bytes[i + 1] = g * a ~/ 255;
    bytes[i + 2] = b * a ~/ 255;
    bytes[i + 3] = a;
  }
}
