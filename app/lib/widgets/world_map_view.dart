import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'world_map_painter.dart';

/// The map picture inside a pan-and-pinch-zoom viewer. The map is twice as wide
/// as it is tall and always at least covers the frame, so wide windows never
/// show empty space. It starts centred.
class WorldMapView extends StatefulWidget {
  const WorldMapView({super.key, required this.image});

  final ui.Image image;

  @override
  State<WorldMapView> createState() => _WorldMapViewState();
}

class _WorldMapViewState extends State<WorldMapView> {
  final TransformationController _controller = TransformationController();
  Size? _lastViewport;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _centre(Size viewport, Size map) {
    if (_lastViewport == viewport) return;
    _lastViewport = viewport;
    final dx = -(map.width - viewport.width) / 2;
    final dy = -(map.height - viewport.height) / 2;
    _controller.value = Matrix4.translationValues(dx, dy, 0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final viewport = Size(box.maxWidth, box.maxHeight);
        final mapWidth = math.max(viewport.width, viewport.height * 2);
        final map = Size(mapWidth, mapWidth / 2);
        _centre(viewport, map);
        return InteractiveViewer(
          transformationController: _controller,
          constrained: false,
          minScale: 1,
          maxScale: 8,
          child: SizedBox(
            width: map.width,
            height: map.height,
            child: CustomPaint(painter: WorldMapPainter(image: widget.image)),
          ),
        );
      },
    );
  }
}