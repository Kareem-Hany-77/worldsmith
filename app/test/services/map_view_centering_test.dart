import 'dart:ui';

import 'package:app/services/map_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('centerOn zooms in and keeps the map covering the frame', () {
    final view = MapViewController();
    view.attach(const Size(400, 300), const Size(600, 300));
    view.centerOn(0.5, 0.5, zoom: 2);
    expect(view.scale, closeTo(2, 1e-9));
    final m = view.transform.value;
    // The map centre (300, 150) at zoom 2 lands in the frame centre (200, 150).
    expect(m.storage[12], closeTo(-400, 1e-6));
    expect(m.storage[13], closeTo(-150, 1e-6));
    view.centerOn(0.0, 0.0, zoom: 2);
    expect(view.transform.value.storage[12], 0);
    expect(view.transform.value.storage[13], 0);
    view.dispose();
  });
}
