import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/cell_position.dart';
import '../models/map_layer.dart';
import '../services/map_view_controller.dart';
import 'map_corner.dart';
import 'map_layer_label.dart';
import 'map_zoom_buttons.dart';
import 'world_map_view.dart';

/// The framed map: parchment border, gold corners, layer plate, zoom buttons
/// and the zoomable map inside. A null [height] fills the space it is given.
class MapCard extends StatelessWidget {
  const MapCard({
    super.key,
    required this.image,
    required this.view,
    required this.layer,
    required this.cellsWide,
    required this.cellsHigh,
    required this.selected,
    required this.onCellTap,
    this.height = 326,
    this.overlayBuilder,
  });

  final ui.Image? image;
  final MapViewController view;
  final MapLayer layer;
  final int cellsWide;
  final int cellsHigh;
  final CellPosition? selected;
  final ValueChanged<CellPosition> onCellTap;
  final double? height;
  final Widget Function(BuildContext context, Size map)? overlayBuilder;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: height,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1C2B30),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: p.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: image == null
                        ? Center(child: CircularProgressIndicator(color: p.leafGold, strokeWidth: 2))
                        : WorldMapView(
                            image: image!,
                            view: view,
                            cellsWide: cellsWide,
                            cellsHigh: cellsHigh,
                            selected: selected,
                            onCellTap: onCellTap,
                            overlayBuilder: overlayBuilder,
                          ),
                  ),
                  Positioned(left: 10, top: 10, child: MapLayerLabel(layer: layer)),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: MapZoomButtons(onZoomIn: view.zoomIn, onZoomOut: view.zoomOut),
                  ),
                ],
              ),
            ),
          ),
          const MapCorner(MapCornerPosition.topLeft),
          const MapCorner(MapCornerPosition.topRight),
          const MapCorner(MapCornerPosition.bottomLeft),
          const MapCorner(MapCornerPosition.bottomRight),
        ],
      ),
    );
  }
}
