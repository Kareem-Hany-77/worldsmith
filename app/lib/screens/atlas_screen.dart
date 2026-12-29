import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/world_data.dart';
import '../models/history_event.dart';
import '../services/atlas_controller.dart';
import '../services/event_builder.dart';
import '../services/map_image_service.dart';
import '../services/map_view_controller.dart';
import '../services/realm_overlay_controller.dart';
import '../services/timeline_controller.dart';
import '../services/theme_service.dart';
import '../services/world_loader.dart';
import '../widgets/atlas_body.dart';
import '../widgets/atlas_header.dart';

/// The main atlas screen: loads the sample world, paints the chosen layer in
/// the current day or night look, and lets you zoom and inspect it.
class AtlasScreen extends StatefulWidget {
  const AtlasScreen({super.key, required this.themeService});

  final ThemeService themeService;

  @override
  State<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends State<AtlasScreen> {
  final WorldLoader _loader = const WorldLoader();
  final MapImageService _painter = const MapImageService();
  final AtlasController _controller = AtlasController();
  final MapViewController _view = MapViewController();
  final RealmOverlayController _overlay = RealmOverlayController();
  TimelineController? _timeline;
  ui.Image? _landMask;
  List<HistoryEvent> _events = const [];

  /// Finished pictures by "mode-layer", so switching back is instant.
  final Map<String, ui.Image> _cache = {};
  final Set<String> _building = {};
  WorldData? _world;
  ui.Image? _image;
  String? _error;

  String get _key => '${widget.themeService.mode.name}-${_controller.layer.name}';

  @override
  void initState() {
    super.initState();
    widget.themeService.addListener(_refreshImage);
    _controller.addListener(_refreshImage);
    _load();
  }

  @override
  void dispose() {
    widget.themeService.removeListener(_refreshImage);
    _controller.removeListener(_refreshImage);
    _timeline?.removeListener(_onYear);
    _timeline?.dispose();
    _overlay.dispose();
    _landMask?.dispose();
    _controller.dispose();
    _view.dispose();
    for (final image in _cache.values) {
      image.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final world = await _loader.loadAsset();
      if (!mounted) return;
      final history = world.history;
      final timeline = TimelineController(
        minYear: history.isEmpty ? 0 : history.startYear,
        maxYear: history.isEmpty ? 0 : history.endYear,
        startYear: 1240,
      );
      timeline.addListener(_onYear);
      setState(() {
        _world = world;
        _timeline = timeline;
        _events = const EventBuilder().build(history);
      });
      if (!history.isEmpty) {
        _overlay.show(world, timeline.year);
        final mask = await _painter.buildLandMask(world);
        if (!mounted) {
          mask.dispose();
          return;
        }
        setState(() => _landMask = mask);
      }
      await _refreshImage();
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not read the world: $e');
    }
  }

  void _onYear() {
    final world = _world;
    final timeline = _timeline;
    if (world == null || timeline == null) return;
    _overlay.show(world, timeline.year);
  }

  Future<void> _refreshImage() async {
    final world = _world;
    if (world == null) return;
    final key = _key;
    final cached = _cache[key];
    if (cached != null) {
      if (mounted) setState(() => _image = cached);
      return;
    }
    if (!_building.add(key)) return;
    final image = await _painter.build(world, widget.themeService.mode, _controller.layer);
    _building.remove(key);
    if (!mounted) {
      image.dispose();
      return;
    }
    _cache[key] = image;
    if (key == _key) setState(() => _image = image);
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
              Expanded(child: _content(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(_error!, style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    final world = _world;
    if (world == null) {
      return Center(child: CircularProgressIndicator(color: context.palette.leafGold, strokeWidth: 2));
    }
    return AtlasBody(
      world: world,
      image: _image,
      controller: _controller,
      view: _view,
      timeline: _timeline!,
      overlay: _overlay,
      landMask: _landMask,
      events: _events,
    );
  }
}
