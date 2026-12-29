import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../services/realm_overlay_controller.dart';
import 'realm_overlay_painter.dart';

/// The realm colours on the map. Ignores touches so taps reach the map.
class RealmOverlayLayer extends StatelessWidget {
  const RealmOverlayLayer({super.key, required this.controller, required this.mask});

  final RealmOverlayController controller;
  final ui.Image? mask;

  @override
  Widget build(BuildContext context) {
    final mask = this.mask;
    if (mask == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: ValueListenableBuilder<ui.Image?>(
        valueListenable: controller.image,
        builder: (context, overlay, _) {
          if (overlay == null) return const SizedBox.shrink();
          return SizedBox.expand(
            child: CustomPaint(painter: RealmOverlayPainter(overlay: overlay, mask: mask)),
          );
        },
      ),
    );
  }
}
