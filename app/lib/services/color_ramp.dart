import 'dart:ui';

/// One colour at a position (0 to 1) along a [ColorRamp].
class RampStop {
  const RampStop(this.t, this.r, this.g, this.b);

  final double t;
  final int r;
  final int g;
  final int b;
}

/// A multi-stop colour gradient. Colours are packed as 0xRRGGBB integers so the
/// map painter can work on millions of pixels without allocating.
class ColorRamp {
  const ColorRamp(this.stops);

  final List<RampStop> stops;

  int at(double t) {
    final v = t < 0 ? 0.0 : (t > 1 ? 1.0 : t);
    for (var i = 1; i < stops.length; i++) {
      final b = stops[i];
      if (v <= b.t) {
        final a = stops[i - 1];
        final span = b.t - a.t;
        final f = span == 0 ? 0.0 : (v - a.t) / span;
        return packRgb(
          (a.r + (b.r - a.r) * f).round(),
          (a.g + (b.g - a.g) * f).round(),
          (a.b + (b.b - a.b) * f).round(),
        );
      }
    }
    final last = stops.last;
    return packRgb(last.r, last.g, last.b);
  }

  /// Evenly spaced colours, for drawing the gradient as a widget.
  List<Color> colors(int count) {
    return [for (var i = 0; i < count; i++) Color(0xFF000000 | at(i / (count - 1)))];
  }
}

int packRgb(int r, int g, int b) => (r << 16) | (g << 8) | b;
int redOf(int rgb) => (rgb >> 16) & 255;
int greenOf(int rgb) => (rgb >> 8) & 255;
int blueOf(int rgb) => rgb & 255;

/// Blends [a] towards [b] by [f] (0 keeps a, 1 gives b).
int mixRgb(int a, int b, double f) {
  return packRgb(
    (redOf(a) + (redOf(b) - redOf(a)) * f).round(),
    (greenOf(a) + (greenOf(b) - greenOf(a)) * f).round(),
    (blueOf(a) + (blueOf(b) - blueOf(a)) * f).round(),
  );
}
