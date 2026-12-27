import 'package:app/services/color_ramp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ramp = ColorRamp([RampStop(0, 0, 0, 0), RampStop(1, 200, 100, 50)]);

  test('ends and midpoint', () {
    expect(ramp.at(0), 0);
    expect(ramp.at(1), packRgb(200, 100, 50));
    expect(ramp.at(0.5), packRgb(100, 50, 25));
  });

  test('values outside 0..1 are clamped', () {
    expect(ramp.at(-3), ramp.at(0));
    expect(ramp.at(9), ramp.at(1));
  });

  test('mixRgb blends two colours', () {
    expect(mixRgb(packRgb(0, 0, 0), packRgb(100, 200, 50), 0.5), packRgb(50, 100, 25));
  });
}
