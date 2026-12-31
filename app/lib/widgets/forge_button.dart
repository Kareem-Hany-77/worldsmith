import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';

/// The big gold button of the New World screen. [filled] is the main action.
class ForgeButton extends StatelessWidget {
  const ForgeButton({super.key, required this.label, required this.onTap, this.filled = true});

  final String label;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 48,
      child: filled
          ? FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: p.chipOn,
                foregroundColor: p.chipOnText,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: Text(label, style: AtlasText.display(p.chipOnText, size: 13, spacing: 2)),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: p.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: Text(label, style: AtlasText.display(p.gold, size: 13, spacing: 2)),
            ),
    );
  }
}
