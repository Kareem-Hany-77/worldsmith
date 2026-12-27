import 'dart:ui';

import 'package:app/services/map_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('starts centred at scale 1', () {
    final v = MapViewController();
    v.attach(const Size(300, 200), const Size(400, 200));
    expect(v.scale, closeTo(1, 1e-9));
    expect(v.transform.value.storage[12], closeTo(-50, 1e-9));
  });

  test('zoom in and out stay between 1 and 8', () {
    final v = MapViewController();
    v.attach(const Size(300, 200), const Size(400, 200));
    for (var i = 0; i < 10; i++) {
      v.zoomIn();
    }
    expect(v.scale, closeTo(8, 1e-6));
    for (var i = 0; i < 20; i++) {
      v.zoomOut();
    }
    expect(v.scale, closeTo(1, 1e-6));
  });

  test('the zoom notifier follows the transform', () {
    final v = MapViewController();
    v.attach(const Size(300, 200), const Size(400, 200));
    v.zoomIn();
    expect(v.zoom.value, greaterThan(1.5));
  });
}