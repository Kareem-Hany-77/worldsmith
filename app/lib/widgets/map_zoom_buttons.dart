import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';

/// The + and - buttons on the right edge of the map.
class MapZoomButtons extends StatelessWidget {
  const MapZoomButtons({super.key, required this.onZoomIn, required this.onZoomOut});

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ZoomButton(icon: Icons.add, tooltip: 'Zoom in', onPressed: onZoomIn),
        const SizedBox(height: 6),
        _ZoomButton(icon: Icons.remove, tooltip: 'Zoom out', onPressed: onZoomOut),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.card.withAlpha(245),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: p.line),
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        padding: EdgeInsets.zero,
        color: p.ink,
        icon: Icon(icon, size: 20),
      ),
    );
  }
}
