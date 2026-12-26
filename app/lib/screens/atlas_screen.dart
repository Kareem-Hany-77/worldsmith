import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/world_data.dart';
import '../services/map_image_service.dart';
import '../services/theme_service.dart';
import '../services/world_loader.dart';
import '../widgets/atlas_header.dart';
import '../widgets/map_card.dart';
import '../widgets/world_summary.dart';

/// The main atlas screen: loads the sample world, paints it, lets you zoom.
class AtlasScreen extends StatefulWidget {
  const AtlasScreen({super.key, required this.themeService});

  final ThemeService themeService;

  @override
  State<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends State<AtlasScreen> {
  final WorldLoader _loader = const WorldLoader();
  final MapImageService _painter = const MapImageService();

  WorldData? _world;
  ui.Image? _image;
  AtlasMode? _imageMode;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.themeService.addListener(_repaintMap);
    _load();
  }

  @override
  void dispose() {
    widget.themeService.removeListener(_repaintMap);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final world = await _loader.loadAsset();
      if (!mounted) return;
      setState(() => _world = world);
      await _repaintMap();
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not read the world: $e');
    }
  }

  Future<void> _repaintMap() async {
    final world = _world;
    final mode = widget.themeService.mode;
    if (world == null || _imageMode == mode) return;
    _imageMode = mode;
    final image = await _painter.build(world, mode);
    if (mounted && _imageMode == mode) setState(() => _image = image);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1),
            radius: 1.3,
            colors: p.isNight
                ? const [Color(0xFF2A1F14), Color(0xFF16110C), Color(0xFF0D0A07)]
                : const [Color(0xFFF5EBD0), Color(0xFFECDFBD), Color(0xFFDDCBA0)],
            stops: const [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtlasHeader(onToggleTheme: widget.themeService.toggle),
              WorldSummary(world: _world),
              const SizedBox(height: 12),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(_error!, style: Theme.of(context).textTheme.bodyMedium),
                )
              else
                MapCard(image: _image),
            ],
          ),
        ),
      ),
    );
  }
}
