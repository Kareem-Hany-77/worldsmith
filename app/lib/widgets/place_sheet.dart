import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/place_info.dart';
import '../services/atlas_text.dart';
import 'gauge_bar.dart';

/// The card under the map: what is at the tapped place, or a hint to tap.
class PlaceSheet extends StatelessWidget {
  const PlaceSheet({super.key, required this.info, this.minHeight = 150});

  final PlaceInfo? info;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.line),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: info == null ? const _EmptyHint(key: ValueKey('empty')) : _Details(info: info!, key: ValueKey(info!.coordinates)),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 126,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.place_outlined, color: p.leafGold, size: 28),
          const SizedBox(height: 8),
          Text('Tap anywhere on the map to read the land.', textAlign: TextAlign.center, style: AtlasText.italic(p.softInk)),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({super.key, required this.info});

  final PlaceInfo info;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(info.title, style: AtlasText.display(p.ink, size: 17)),
                  const SizedBox(height: 2),
                  Text(info.kind, style: AtlasText.body(p.softInk, size: 12)),
                ],
              ),
            ),
            Text(info.coordinates, style: AtlasText.italic(p.softInk, size: 11)),
          ],
        ),
        if (info.ownerName != null) ...[
          const SizedBox(height: 6),
          _OwnerRow(name: info.ownerName!, rgb: info.ownerRgb),
          if (info.languageName != null) _LanguageRow(name: info.languageName!, word: info.languageWord),
        ],
        const SizedBox(height: 6),
        Text(info.blurb, style: AtlasText.italic(p.softInk, size: 12.5)),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < info.gauges.length; i++) ...[
              if (i > 0) const SizedBox(width: 14),
              Expanded(child: GaugeBar(reading: info.gauges[i])),
            ],
          ],
        ),
      ],
    );
  }
}

class _OwnerRow extends StatelessWidget {
  const _OwnerRow({required this.name, required this.rgb});

  final String name;
  final int? rgb;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final swatch = rgb == null ? p.track : Color(0xFF000000 | rgb!);
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: swatch, shape: BoxShape.circle, border: Border.all(color: p.line)),
        ),
        const SizedBox(width: 8),
        Text(rgb == null ? name : 'Ruled by $name', style: AtlasText.display(p.ink, size: 12, spacing: 0.6)),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.name, required this.word});

  final String name;
  final String? word;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: 3, left: 20),
      child: Text(
        word == null ? 'Speaks $name' : 'Speaks $name \u00b7 $word',
        style: AtlasText.italic(p.softInk, size: 12),
      ),
    );
  }
}
