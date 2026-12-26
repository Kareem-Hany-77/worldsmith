import 'package:flutter/material.dart';

/// One gold map-frame corner flourish, drawn for the top-left; the map card
/// flips it for the other three corners.
class CornerOrnamentPainter extends CustomPainter {
  const CornerOrnamentPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 22;
    canvas.scale(s);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final outer = Path()
      ..moveTo(2, 20)
      ..lineTo(2, 6)
      ..arcToPoint(const Offset(6, 2), radius: const Radius.circular(4))
      ..lineTo(20, 2);
    final inner = Path()
      ..moveTo(7, 15)
      ..lineTo(7, 9)
      ..arcToPoint(const Offset(9, 7), radius: const Radius.circular(2))
      ..lineTo(15, 7);
    canvas.drawPath(outer, stroke);
    canvas.drawPath(inner, stroke);
    canvas.drawCircle(const Offset(2, 2), 1.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(CornerOrnamentPainter old) => old.color != color;
}
