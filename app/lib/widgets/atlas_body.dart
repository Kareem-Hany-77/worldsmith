import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/cell_position.dart';
import '../models/history_event.dart';
import '../models/place_info.dart';
import '../models/world_data.dart';
import '../services/atlas_controller.dart';
import '../services/event_builder.dart';
import '../services/map_view_controller.dart';
import '../services/place_inspector.dart';
import '../services/realm_overlay_controller.dart';
import '../services/timeline_controller.dart';
import 'layer_chip_bar.dart';
import 'map_card.dart';
import 'map_markers_layer.dart';
import 'place_sheet.dart';
import 'realm_overlay_layer.dart';
import 'timeline_card.dart';
import 'world_summary.dart';
import 'year_banner.dart';

/// Everything under the header. On a phone it is one scrolling column; on a
/// wide window the map takes the left and the details sit in a side panel.
class AtlasBody extends StatelessWidget {
  const AtlasBody({
    super.key,
    required this.world,
    required this.image,
    required this.controller,
    required this.view,
    required this.timeline,
    required this.overlay,
    required this.landMask,
    required this.events,
  });

  static const wideBreakpoint = 760.0;
  static const sidePanelWidth = 340.0;

  final WorldData world;
  final ui.Image? image;
  final AtlasController controller;
  final MapViewController view;
  final TimelineController timeline;
  final RealmOverlayController overlay;
  final ui.Image? landMask;
  final List<HistoryEvent> events;

  bool get _hasHistory => !world.history.isEmpty;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, timeline]),
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, box) =>
              box.maxWidth >= wideBreakpoint ? _wide(context) : _narrow(context),
        );
      },
    );
  }

  PlaceInfo? get _info {
    final cell = controller.selected;
    if (cell == null) return null;
    return const PlaceInspector().inspect(world, cell, year: _hasHistory ? timeline.year : null);
  }

  Widget _header() {
    return _hasHistory ? YearBanner(world: world, year: timeline.year) : WorldSummary(world: world);
  }

  Widget? _timelineCard() {
    if (!_hasHistory) return null;
    return TimelineCard(
      timeline: timeline,
      latest: const EventBuilder().latestAt(events, timeline.year),
    );
  }

  Widget _chips({bool wrap = false}) {
    return LayerChipBar(
      layer: controller.layer,
      onPick: controller.setLayer,
      wrap: wrap,
      showRealms: _hasHistory ? controller.showRealms : null,
      onToggleRealms: controller.toggleRealms,
    );
  }

  Widget _overlays(BuildContext context, Size map) {
    if (!_hasHistory || !controller.showRealms) return const SizedBox.shrink();
    return Stack(
      children: [
        Positioned.fill(child: RealmOverlayLayer(controller: overlay, mask: landMask)),
        Positioned.fill(
          child: MapMarkersLayer(
            history: world.history,
            year: timeline.year,
            view: view,
            mapSize: map,
            cellsWide: world.width,
            cellsHigh: world.height,
          ),
        ),
      ],
    );
  }

  Widget _mapCard(double? height) {
    return MapCard(
      image: image,
      view: view,
      layer: controller.layer,
      cellsWide: world.width,
      cellsHigh: world.height,
      selected: controller.selected,
      onCellTap: (CellPosition c) => controller.select(c),
      height: height,
      overlayBuilder: _hasHistory ? _overlays : null,
    );
  }

  Widget _narrow(BuildContext context) {
    final card = _timelineCard();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _mapCard(326)),
          if (card != null) ...[
            const SizedBox(height: 10),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: card),
          ],
          const SizedBox(height: 6),
          _chips(),
          const SizedBox(height: 4),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: PlaceSheet(info: _info)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _wide(BuildContext context) {
    final card = _timelineCard();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _mapCard(null)),
          const SizedBox(width: 16),
          SizedBox(
            width: sidePanelWidth,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 14),
                  if (card != null) ...[card, const SizedBox(height: 10)],
                  _chips(wrap: true),
                  const SizedBox(height: 10),
                  PlaceSheet(info: _info),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
