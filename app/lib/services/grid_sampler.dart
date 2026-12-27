import 'dart:math' as math;

import '../models/biome_info.dart';
import '../models/map_pixel.dart';
import '../models/world_data.dart';
import '../models/world_layer.dart';

/// Reads the world grid at fractional positions. The world wraps east-west, so
/// the map has no seam. Cell centres sit at x + 0.5.
class GridSampler {
  GridSampler(this.world);

  final WorldData world;

  int _wrapX(int x) => ((x % world.width) + world.width) % world.width;
  int _clampY(int y) => math.min(world.height - 1, math.max(0, y));

  /// Bilinear value of [layer] at ([fx], [fy]).
  double sample(WorldLayer layer, double fx, double fy) {
    final x = fx - 0.5;
    final y = fy - 0.5;
    final x0 = x.floor();
    final y0 = y.floor();
    final tx = x - x0;
    final ty = y - y0;
    double at(int cx, int cy) => layer.valueAt(world.indexOf(_wrapX(cx), _clampY(cy)));
    final top = at(x0, y0) * (1 - tx) + at(x0 + 1, y0) * tx;
    final bottom = at(x0, y0 + 1) * (1 - tx) + at(x0 + 1, y0 + 1) * tx;
    return top * (1 - ty) + bottom * ty;
  }

  /// The closest of the four surrounding cells that matches land or water, so
  /// a smoothed coastline never picks up an ocean colour on land.
  BiomeInfo nearestBiome(double fx, double fy, {required bool wantWater}) {
    final bx = fx - 0.5;
    final by = fy - 0.5;
    final x0 = bx.floor();
    final y0 = by.floor();
    BiomeInfo? best;
    BiomeInfo? any;
    var bestD = double.infinity;
    var anyD = double.infinity;
    for (var dy = 0; dy <= 1; dy++) {
      for (var dx = 0; dx <= 1; dx++) {
        final cx = x0 + dx;
        final cy = y0 + dy;
        final d = (cx - bx) * (cx - bx) + (cy - by) * (cy - by);
        final biome = world.biomeAt(_wrapX(cx), _clampY(cy));
        if (d < anyD) {
          any = biome;
          anyD = d;
        }
        if (biome.isWater == wantWater && d < bestD) {
          best = biome;
          bestD = d;
        }
      }
    }
    return best ?? any!;
  }

  /// Fills [p] with everything the colourisers need at ([fx], [fy]).
  void fill(MapPixel p, double fx, double fy) {
    final sea = world.seaLevel;
    final e = sample(world.elevation, fx, fy);
    p.elevation = e;
    p.isLand = e >= sea;
    p.coastDistance = (e - sea).abs();
    p.height01 = p.isLand ? _unit((e - sea) / (1 - sea)) : 0;
    p.depth01 = p.isLand ? 0 : _unit((sea - e) / sea);
    p.temperature = sample(world.temperature, fx, fy);
    p.rainfall = sample(world.rainfall, fx, fy);
    const d = 0.7;
    p.slope = sample(world.elevation, fx - d, fy - d) - sample(world.elevation, fx + d, fy + d);
    p.biome = nearestBiome(fx, fy, wantWater: !p.isLand);
  }

  double _unit(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);
}
