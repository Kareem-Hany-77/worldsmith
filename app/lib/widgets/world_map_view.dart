import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/cell_position.dart';
import '../services/map_view_controller.dart';
import 'selection_marker.dart';
import 'world_map_painter.dart';

/// The map picture inside a pan-and-pinch-zoom viewer. The map is twice as wide
/// as it is tall and always at least covers the frame. Tapping reports the cell
/// under the finger.
class WorldMapView extends StatelessWidget {
  const WorldMapView({
    super.key,
    required this.image,
    required this.view,
    required this.cellsWide,
    required this.cellsHigh,
    required this.selected,
    required this.onCellTap,
    this.overlayBuilder,
  });

  final ui.Image image;
  final MapViewController view;
  final int cellsWide;
  final int cellsHigh;
  final CellPosition? selected;
  final ValueChanged<CellPosition> onCellTap;

  /// Extra layers drawn above the map and below the selection marker. Gets
  /// the size of the map in pixels.
  final Widget Function(BuildContext context, Size map)? overlayBuilder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final viewport = Size(box.maxWidth, box.maxHeight);
        final mapWidth = math.max(viewport.width, viewport.height * 2);
        final map = Size(mapWidth, mapWidth / 2);
        view.attach(viewport, map);
        return InteractiveViewer(
          transformationController: view.transform,
          constrained: false,
          minScale: view.minScale,
          maxScale: view.maxScale,
          child: SizedBox(
            width: map.width,
            height: map.height,
            child: GestureDetector(
              onTapUp: (d) => onCellTap(_cellAt(d.localPosition, map)),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: WorldMapPainter(image: image))),
                  if (overlayBuilder != null) Positioned.fill(child: overlayBuilder!(context, map)),
                  if (selected != null) _marker(map),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  CellPosition _cellAt(Offset local, Size map) {
    final x = (local.dx / map.width * cellsWide).floor().clamp(0, cellsWide - 1).toInt();
    final y = (local.dy / map.height * cellsHigh).floor().clamp(0, cellsHigh - 1).toInt();
    return CellPosition(x, y);
  }

  Widget _marker(Size map) {
    final cx = (selected!.x + 0.5) / cellsWide * map.width;
    final cy = (selected!.y + 0.5) / cellsHigh * map.height;
    const half = SelectionMarker.size / 2;
    return Positioned(
      left: cx - half,
      top: cy - half,
      child: SelectionMarker(zoom: view.zoom),
    );
  }
}
