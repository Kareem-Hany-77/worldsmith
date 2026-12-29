import 'package:flutter/material.dart';

import '../services/atlas_text.dart';

/// Map lettering: the text sits on a soft halo so it reads on any colour.
class MarkerLabel extends StatelessWidget {
  const MarkerLabel({super.key, required this.text, required this.night, this.capital = false});

  final String text;
  final bool night;
  final bool capital;

  @override
  Widget build(BuildContext context) {
    final ink = night ? const Color(0xFFF5E9C8) : const Color(0xFF2B1D0C);
    final halo = night ? const Color(0xE6120D08) : const Color(0xE6F5ECD3);
    final shadows = [
      for (final o in const [Offset(1, 0), Offset(-1, 0), Offset(0, 1), Offset(0, -1)])
        Shadow(color: halo, offset: o, blurRadius: 1.5),
    ];
    final style = capital
        ? AtlasText.display(ink, size: 11, spacing: 1.6).copyWith(shadows: shadows)
        : AtlasText.italic(ink, size: 10.5).copyWith(shadows: shadows);
    return Text(capital ? text.toUpperCase() : text, maxLines: 1, softWrap: false, style: style);
  }
}
