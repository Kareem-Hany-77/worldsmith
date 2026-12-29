import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Paints the territory picture stretched over the map, then cuts it to the
/// coastline with the land mask so the colour never spills onto the sea.
class RealmOverlayPainter extends CustomPainter {
  const RealmOverlayPainter({required this.overlay, required this.mask});

  final ui.Image overlay;
  final ui.Image mask;

  @override
  void paint(Canvas canvas, Size size) {
    final dst = Offset.zero & size;
    canvas.saveLayer(dst, Paint());
    canvas.drawImageRect(
      overlay,
      Rect.fromLTWH(0, 0, overlay.width.toDouble(), overlay.height.toDouble()),
      dst,
      Paint()..filterQuality = FilterQuality.high,
    );
    canvas.drawImageRect(
      mask,
      Rect.fromLTWH(0, 0, mask.width.toDouble(), mask.height.toDouble()),
      dst,
      Paint()
        ..filterQuality = FilterQuality.high
        ..blendMode = BlendMode.dstIn,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(RealmOverlayPainter old) => old.overlay != overlay || old.mask != mask;
}
