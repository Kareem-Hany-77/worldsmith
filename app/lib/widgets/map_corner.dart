import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import 'corner_ornament_painter.dart';

enum MapCornerPosition { topLeft, topRight, bottomLeft, bottomRight }

/// A flourish placed in one corner of the map frame.
class MapCorner extends StatelessWidget {
  const MapCorner(this.position, {super.key});

  final MapCornerPosition position;

  @override
  Widget build(BuildContext context) {
    final flipX = position == MapCornerPosition.topRight || position == MapCornerPosition.bottomRight;
    final flipY = position == MapCornerPosition.bottomLeft || position == MapCornerPosition.bottomRight;
    return Positioned(
      left: (position == MapCornerPosition.topLeft || position == MapCornerPosition.bottomLeft) ? -1 : null,
      right: flipX ? -1 : null,
      top: !flipY ? -1 : null,
      bottom: flipY ? -1 : null,
      child: IgnorePointer(
        child: Transform.scale(
          scaleX: flipX ? -1 : 1,
          scaleY: flipY ? -1 : 1,
          child: CustomPaint(
            size: const Size(22, 22),
            painter: CornerOrnamentPainter(context.palette.leafGold),
          ),
        ),
      ),
    );
  }
}
