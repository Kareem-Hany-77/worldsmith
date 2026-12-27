import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';

/// A gold dot with a soft ping ring, marking the tapped cell. It stays the
/// same size on screen however far the map is zoomed.
class SelectionMarker extends StatefulWidget {
  const SelectionMarker({super.key, required this.zoom});

  /// Reports the current map zoom (1 and up) so the marker can cancel it out.
  final ValueListenable<double> zoom;

  static const size = 44.0;

  @override
  State<SelectionMarker> createState() => _SelectionMarkerState();
}

class _SelectionMarkerState extends State<SelectionMarker> with SingleTickerProviderStateMixin {
  late final AnimationController _ping = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _ping.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IgnorePointer(
      child: ValueListenableBuilder<double>(
        valueListenable: widget.zoom,
        builder: (context, zoom, _) => Transform.scale(
          scale: 1 / zoom,
          child: SizedBox(
            width: SelectionMarker.size,
            height: SelectionMarker.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _ping,
                  builder: (context, _) => Opacity(
                    opacity: (1 - _ping.value) * 0.9,
                    child: Container(
                      width: 12 + 28 * _ping.value,
                      height: 12 + 28 * _ping.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: p.leafGold, width: 2),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: p.leafGold,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.card, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 4, offset: Offset(0, 1))],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
