import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Draws the pre-rendered world picture, stretched to fill the canvas.
class WorldMapPainter extends CustomPainter {
  const WorldMapPainter({required this.image});

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final dst = Offset.zero & size;
    final paint = Paint()..filterQuality = FilterQuality.high;
    canvas.drawImageRect(image, src, dst, paint);
  }

  @override
  bool shouldRepaint(WorldMapPainter old) => old.image != image;
}
