import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';

/// The seed text box with a dice button that rolls a new one.
class ForgeSeedField extends StatelessWidget {
  const ForgeSeedField({super.key, required this.controller, required this.onChanged, required this.onRoll});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onRoll;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: AtlasText.body(p.ink, size: 16),
            cursorColor: p.leafGold,
            decoration: InputDecoration(
              filled: true,
              fillColor: p.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: p.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: p.leafGold, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          onPressed: onRoll,
          tooltip: 'Roll a new seed',
          icon: Icon(Icons.casino_outlined, color: p.gold),
          style: IconButton.styleFrom(side: BorderSide(color: p.line), minimumSize: const Size(48, 48)),
        ),
      ],
    );
  }
}
