import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import 'map_corner.dart';
import 'world_map_view.dart';

/// The framed map: parchment border, gold corners, and the zoomable map inside.
class MapCard extends StatelessWidget {
  const MapCard({super.key, required this.image, this.height = 326});

  final ui.Image? image;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
              child: image == null
                  ? Center(child: CircularProgressIndicator(color: p.leafGold, strokeWidth: 2))
                  : WorldMapView(image: image!),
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
