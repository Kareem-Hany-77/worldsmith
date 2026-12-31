import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';

/// A small caps heading above a field on the New World screen.
class ForgeFieldLabel extends StatelessWidget {
  const ForgeFieldLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Text(text, style: AtlasText.label(p.softInk, size: 10.5)),
        const Spacer(),
        if (trailing != null) Text(trailing!, style: AtlasText.body(p.ink, size: 12)),
      ],
    );
  }
}
