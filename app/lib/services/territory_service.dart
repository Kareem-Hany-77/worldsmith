import 'dart:typed_data';

import '../models/history_data.dart';
import '../models/world_data.dart';

/// Works out who owns which cell in a given year. This is the same rule as
/// the engine's `Civilization.owner_at` (see docs/world-format.md).
class TerritoryService {
  const TerritoryService();

  /// Costs in world.json are rounded to tenths, so allow a hair of slack.
  static const tolerance = 0.05;

  /// Realm id that owns cell ([x], [y]) in [year], or -1 for nobody.
  int ownerAt(HistoryData history, int width, int x, int y, int year) {
    final index = y * width + x;
    var bestId = -1;
    double? bestScore;
    for (final realm in history.realms) {
      final reach = realm.reachAt(year);
      if (reach <= 0) continue;
      final raw = realm.cost[index];
      if (raw < 0) continue;
      final d = raw / realm.costScale;
      if (d > reach + tolerance) continue;
      final score = d / reach;
      if (bestScore == null || score < bestScore) {
        bestId = realm.id;
        bestScore = score;
      }
    }
    return bestId;
  }

  /// The owner of every cell in [year], row by row.
  Int16List ownersAt(WorldData world, int year) {
    final owners = Int16List(world.width * world.height);
    for (var y = 0; y < world.height; y++) {
      for (var x = 0; x < world.width; x++) {
        owners[y * world.width + x] = ownerAt(world.history, world.width, x, y, year);
      }
    }
    return owners;
  }
}
