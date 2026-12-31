import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../services/atlas_controller.dart';
import '../services/map_image_service.dart';
import '../services/map_view_controller.dart';
import '../services/realm_overlay_controller.dart';
import '../services/theme_service.dart';
import '../services/world_session.dart';
import '../widgets/atlas_body.dart';

/// The atlas tab: paints the session's world in the chosen layer and the
/// current day or night look, with realms and the timeline on top.
class AtlasScreen extends StatefulWidget {
  const AtlasScreen({
    super.key,
    required this.themeService,
    required this.session,
    required this.controller,
    required this.view,
  });

  final ThemeService themeService;
  final WorldSession session;
  final AtlasController controller;
  final MapViewController view;

  @override
  State<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends State<AtlasScreen> {
  final MapImageService _painter = const MapImageService();
  final RealmOverlayController _overlay = RealmOverlayController();

  /// Finished pictures by "revision-mode-layer", so switching back is instant.
  final Map<String, ui.Image> _cache = {};
  final Set<String> _building = {};
  ui.Image? _image;
  ui.Image? _landMask;
  int _shownRevision = -1;

  String get _key =>
      '${widget.session.revision}-${widget.themeService.mode.name}-${widget.controller.layer.name}';

  @override
  void initState() {
    super.initState();
    widget.themeService.addListener(_refreshImage);
    widget.controller.addListener(_refreshImage);
    widget.session.addListener(_onSession);
    widget.session.timeline.addListener(_onYear);
    _onSession();
  }

  @override
  void dispose() {
    widget.themeService.removeListener(_refreshImage);
    widget.controller.removeListener(_refreshImage);
    widget.session.removeListener(_onSession);
    widget.session.timeline.removeListener(_onYear);
    _overlay.dispose();
    _landMask?.dispose();
    for (final image in _cache.values) {
      image.dispose();
    }
    super.dispose();
  }

  Future<void> _onSession() async {
    final world = widget.session.world;
    if (world == null || widget.session.revision == _shownRevision) return;
    final revision = _shownRevision = widget.session.revision;
    _cache.clear();
    _landMask = null;
    if (!world.history.isEmpty) {
      _overlay.show(world, widget.session.timeline.year);
      final mask = await _painter.buildLandMask(world);
      if (!mounted || revision != _shownRevision) return;
      setState(() => _landMask = mask);
    }
    await _refreshImage();
  }

  void _onYear() {
    final world = widget.session.world;
    if (world == null || world.history.isEmpty) return;
    _overlay.show(world, widget.session.timeline.year);
  }

  Future<void> _refreshImage() async {
    final world = widget.session.world;
    if (world == null) return;
    final key = _key;
    final cached = _cache[key];
    if (cached != null) {
      if (mounted) setState(() => _image = cached);
      return;
    }
    if (!_building.add(key)) return;
    final image = await _painter.build(world, widget.themeService.mode, widget.controller.layer);
    _building.remove(key);
    if (!mounted || !key.startsWith('${widget.session.revision}-')) {
      return;
    }
    _cache[key] = image;
    if (key == _key) setState(() => _image = image);
  }

  @override
  Widget build(BuildContext context) {
    final world = widget.session.world;
    if (widget.session.error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(widget.session.error!, style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    if (world == null) {
      return Center(child: CircularProgressIndicator(color: context.palette.leafGold, strokeWidth: 2));
    }
    return AtlasBody(
      world: world,
      image: _image,
      controller: widget.controller,
      view: widget.view,
      timeline: widget.session.timeline,
      overlay: _overlay,
      landMask: _landMask,
      events: widget.session.events,
    );
  }
}
