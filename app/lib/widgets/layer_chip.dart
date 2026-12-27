import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';

/// One pill in the layer bar.
class LayerChip extends StatelessWidget {
  const LayerChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = selected ? p.chipOn : p.card;
    final fg = selected ? p.chipOnText : p.ink;
    final border = selected ? p.chipOn : p.line;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border),
              ),
              child: Text(label, style: AtlasText.display(fg, size: 12, spacing: 1)),
            ),
          ),
        ),
      ),
    );
  }
}
