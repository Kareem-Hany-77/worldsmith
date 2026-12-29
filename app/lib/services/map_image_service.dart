import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/atlas_palette.dart';
import '../models/map_layer.dart';
import '../models/map_pixel.dart';
import '../models/world_data.dart';
import 'color_ramp.dart';
import 'grid_sampler.dart';
import 'layer_colorizer.dart';

/// Paints a world into a picture in the atlas style: smooth coastlines drawn
/// with an ink edge, hillshaded land, a depth-shaded sea, and a warm dark tint
/// at night.
class MapImageService {
  const MapImageService({this.upscale = 4});

  /// Output pixels per world cell.
  final int upscale;

  static const _ink = 0x3A2812;
  static const _coastBand = 0.012;

  Future<ui.Image> build(WorldData world, AtlasMode mode, MapLayer layer) async {
    // Let the screen draw its loading state before the heavy loop starts.
    await Future<void>.delayed(Duration.zero);
    final colorizer = LayerColorizer.forLayer(layer);
    final sampler = GridSampler(world);
    final pixel = MapPixel();
    final w = world.width * upscale;
    final h = world.height * upscale;
    final bytes = Uint8List(w * h * 4);
    final night = mode == AtlasMode.night;
    for (var py = 0; py < h; py++) {
      final fy = (py + 0.5) / upscale;
      for (var px = 0; px < w; px++) {
        sampler.fill(pixel, (px + 0.5) / upscale, fy);
        final rgb = _shade(pixel, colorizer, night);
        final i = (py * w + px) * 4;
        bytes[i] = redOf(rgb);
        bytes[i + 1] = greenOf(rgb);
        bytes[i + 2] = blueOf(rgb);
        bytes[i + 3] = 255;
      }
    }
    return _decode(bytes, w, h);
  }

  /// A white picture that is opaque on land and clear at sea, with the same
  /// smooth coastline as the map. Used to cut the realm colours to the shore.
  Future<ui.Image> buildLandMask(WorldData world, {int scale = 4}) async {
    await Future<void>.delayed(Duration.zero);
    final sampler = GridSampler(world);
    final w = world.width * scale;
    final h = world.height * scale;
    final bytes = Uint8List(w * h * 4);
    for (var py = 0; py < h; py++) {
      final fy = (py + 0.5) / scale;
      for (var px = 0; px < w; px++) {
        final e = sampler.sample(world.elevation, (px + 0.5) / scale, fy);
        if (e < world.seaLevel) continue;
        final i = (py * w + px) * 4;
        bytes[i] = 255;
        bytes[i + 1] = 255;
        bytes[i + 2] = 255;
        bytes[i + 3] = 255;
      }
    }
    return _decode(bytes, w, h);
  }

  int _shade(MapPixel p, LayerColorizer colorizer, bool night) {
    var rgb = p.isLand ? colorizer.landColor(p) : colorizer.waterColor(p);
    var r = redOf(rgb).toDouble();
    var g = greenOf(rgb).toDouble();
    var b = blueOf(rgb).toDouble();
    if (p.isLand) {
      var shade = 1 + p.slope * 9 * (0.5 + p.height01);
      shade = shade < 0.7 ? 0.7 : (shade > 1.3 ? 1.3 : shade);
      r *= shade;
      g *= shade;
      b *= shade;
      final t = 1 - p.coastDistance / _coastBand;
      if (t > 0) {
        final k = t * 0.55;
        r += (redOf(_ink) - r) * k;
        g += (greenOf(_ink) - g) * k;
        b += (blueOf(_ink) - b) * k;
      }
    }
    if (night) {
      r *= 0.50;
      g *= 0.44;
      b *= 0.40;
    }
    return packRgb(_byte(r), _byte(g), _byte(b));
  }

  int _byte(double v) => v < 0 ? 0 : (v > 255 ? 255 : v.round());

  Future<ui.Image> _decode(Uint8List bytes, int w, int h) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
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
