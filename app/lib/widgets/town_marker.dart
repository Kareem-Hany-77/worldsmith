import 'package:flutter/material.dart';

import '../models/town_info.dart';
import 'marker_label.dart';

/// A small dot for a town, named once the map is zoomed in far enough.
class TownMarker extends StatelessWidget {
  const TownMarker({super.key, required this.town, required this.zoom, required this.night});

  static const width = 120.0;
  static const height = 30.0;
  static const labelZoom = 2.5;

  final TownInfo town;
  final double zoom;
  final bool night;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.scale(
        scale: 1 / zoom,
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: night ? const Color(0xFFF5E9C8) : const Color(0xFF2B1D0C),
                  shape: BoxShape.circle,
                  border: Border.all(color: night ? const Color(0xFF120D08) : const Color(0xFFF5ECD3), width: 1),
                ),
              ),
              if (zoom >= labelZoom)
                Positioned(
                  left: 0,
                  right: 0,
                  top: height / 2 + 4,
                  child: Center(child: MarkerLabel(text: town.name, night: night)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
