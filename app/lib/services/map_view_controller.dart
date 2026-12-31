import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Owns the pan and zoom of the map, so buttons can zoom it as well as fingers.
class MapViewController {
  MapViewController({this.minScale = 1, this.maxScale = 8}) {
    transform.addListener(() => zoom.value = scale);
  }

  final double minScale;
  final double maxScale;
  final TransformationController transform = TransformationController();

  /// The current zoom (1 and up), for widgets that must cancel it out.
  final ValueNotifier<double> zoom = ValueNotifier<double>(1);

  Size _viewport = Size.zero;
  Size _map = Size.zero;

  double get scale => transform.value.getMaxScaleOnAxis();

  /// Tells the controller how big the frame and the map are. The map starts
  /// centred, and is centred again if the window is resized.
  void attach(Size viewport, Size map) {
    if (viewport == _viewport && map == _map) return;
    final first = _viewport == Size.zero;
    _viewport = viewport;
    _map = map;
    final centred = Matrix4.translationValues(
      -(map.width - viewport.width) / 2,
      -(map.height - viewport.height) / 2,
      0.0,
    );
    if (first) {
      transform.value = centred;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => transform.value = centred);
    }
  }

  void zoomIn() => _zoomBy(1.6);
  void zoomOut() => _zoomBy(1 / 1.6);

  void _zoomBy(double factor) {
    final current = scale;
    final target = (current * factor).clamp(minScale, maxScale).toDouble();
    final k = target / current;
    final cx = _viewport.width / 2;
    final cy = _viewport.height / 2;
    final next = Matrix4.translationValues(cx, cy, 0.0) *
        Matrix4.diagonal3Values(k, k, 1.0) *
        Matrix4.translationValues(-cx, -cy, 0.0) *
        transform.value;
    _apply(next);
  }

  /// Zooms to [zoom] and puts the map point ([fx], [fy]) (each 0 to 1) in the
  /// middle of the frame, as far as the map edges allow.
  void centerOn(double fx, double fy, {double zoom = 3}) {
    if (_viewport == Size.zero) return;
    final s = zoom.clamp(minScale, maxScale).toDouble();
    final next = Matrix4.diagonal3Values(s, s, 1.0);
    next.storage[12] = _viewport.width / 2 - fx * _map.width * s;
    next.storage[13] = _viewport.height / 2 - fy * _map.height * s;
    _apply(next);
  }

  /// Keeps the map covering the frame, then shows it.
  void _apply(Matrix4 next) {
    final s = next.getMaxScaleOnAxis();
    final minX = _viewport.width - _map.width * s;
    final minY = _viewport.height - _map.height * s;
    next.storage[12] = next.storage[12].clamp(minX < 0 ? minX : 0.0, 0.0).toDouble();
    next.storage[13] = next.storage[13].clamp(minY < 0 ? minY : 0.0, 0.0).toDouble();
    transform.value = next;
  }

  void dispose() {
    transform.dispose();
    zoom.dispose();
  }
}
