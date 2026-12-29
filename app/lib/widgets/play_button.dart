import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';

/// The round play / pause button of the timeline.
class PlayButton extends StatelessWidget {
  const PlayButton({super.key, required this.playing, required this.onTap});

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.chipOn,
            border: Border.all(color: p.leafGold, width: 1.5),
          ),
          child: Icon(playing ? Icons.pause : Icons.play_arrow, color: p.chipOnText, size: 24),
        ),
      ),
    );
  }
}
