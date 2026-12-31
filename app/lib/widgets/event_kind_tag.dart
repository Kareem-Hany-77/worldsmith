import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';

/// The little word on an event card ("Realm", "Fall", "Town").
class EventKindTag extends StatelessWidget {
  const EventKindTag({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.line),
      ),
      child: Text(text.toUpperCase(), style: AtlasText.display(p.gold, size: 9.5, spacing: 1.4)),
    );
  }
}
