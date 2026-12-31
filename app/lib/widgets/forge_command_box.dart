import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_text.dart';

/// The command to run in the engine folder, with a copy button.
class ForgeCommandBox extends StatelessWidget {
  const ForgeCommandBox({super.key, required this.command});

  final String command;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
      ),
      child: Row(
        children: [
          Expanded(child: SelectableText(command, style: AtlasText.body(p.ink, size: 12.5))),
          IconButton(
            tooltip: 'Copy',
            icon: Icon(Icons.copy_outlined, size: 18, color: p.gold),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: command));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Command copied')));
            },
          ),
        ],
      ),
    );
  }
}
