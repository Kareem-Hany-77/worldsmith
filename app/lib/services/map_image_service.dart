import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/atlas_palette.dart';
import '../models/world_data.dart';

/// Paints a world's biomes into a picture: biome colours with soft hillshading
/// (light from the north-west), warmed and darkened in night mode.
class MapImageService {
  const MapImageService({this.upscale = 4});

  /// Output pixels per world cell.
  final int upscale;

  Future<ui.Image> build(WorldData world, AtlasMode mode) {
    final w = world.width * upscale;
    final h = world.height * upscale;
    final pixels = Uint8List(w * h * 4);
    final night = mode == AtlasMode.night;
    for (var py = 0; py < h; py++) {
      final fy = (py + 0.5) / upscale;
      final cy = math.min(world.height - 1, fy.floor());
      for (var px = 0; px < w; px++) {
        final fx = (px + 0.5) / upscale;
        final cx = math.min(world.width - 1, fx.floor());
        final biome = world.biomeAt(cx, cy);
        var shade = 1.0;
        if (!biome.isWater) {
          final d = 0.7;
          final slope = _elev(world, fx - d, fy - d) - _elev(world, fx + d, fy + d);
          shade = (1.0 + slope * 9).clamp(0.72, 1.28);
        }
        var r = biome.r * shade;
        var g = biome.g * shade;
        var b = biome.b * shade;
        if (night) {
          r *= 0.50;
          g *= 0.44;
          b *= 0.40;
        }
        final i = (py * w + px) * 4;
        pixels[i] = r.clamp(0, 255).round();
        pixels[i + 1] = g.clamp(0, 255).round();
        pixels[i + 2] = b.clamp(0, 255).round();
        pixels[i + 3] = 255;
      }
    }
    return _decode(pixels, w, h);
  }

  /// Bilinear elevation at a fractional cell position (wraps east-west).
  double _elev(WorldData world, double fx, double fy) {
    final x = fx - 0.5;
    final y = (fy - 0.5).clamp(0.0, world.height - 1.0);
    final x0 = x.floor();
    final y0 = y.floor();
    final tx = x - x0;
    final ty = y - y0;
    int wrap(int v) => ((v % world.width) + world.width) % world.width;
    final y1 = math.min(world.height - 1, y0 + 1);
    final a = world.elevationAt(wrap(x0), y0);
    final b = world.elevationAt(wrap(x0 + 1), y0);
    final c = world.elevationAt(wrap(x0), y1);
    final d = world.elevationAt(wrap(x0 + 1), y1);
    return (a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty;
  }

  Future<ui.Image> _decode(Uint8List pixels, int w, int h) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: w,
      height: h,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
