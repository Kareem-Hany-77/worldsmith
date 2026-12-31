import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';

/// The warm radial wash behind every screen, light or dark.
class ParchmentBackground extends StatelessWidget {
  const ParchmentBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final night = context.palette.isNight;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -1),
          radius: 1.3,
          colors: night
              ? const [Color(0xFF2A1F14), Color(0xFF16110C), Color(0xFF0D0A07)]
              : const [Color(0xFFF5EBD0), Color(0xFFECDFBD), Color(0xFFDDCBA0)],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: child,
    );
  }
}
