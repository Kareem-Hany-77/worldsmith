import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/cell_position.dart';
import '../models/place_info.dart';
import '../models/world_data.dart';
import '../services/atlas_controller.dart';
import '../services/map_view_controller.dart';
import '../services/place_inspector.dart';
import 'layer_chip_bar.dart';
import 'map_card.dart';
import 'place_sheet.dart';
import 'world_summary.dart';

/// Everything under the header. On a phone it is one scrolling column; on a
/// wide window the map takes the left and the details sit in a side panel.
class AtlasBody extends StatelessWidget {
  const AtlasBody({
    super.key,
    required this.world,
    required this.image,
    required this.controller,
    required this.view,
  });

  static const wideBreakpoint = 760.0;
  static const sidePanelWidth = 340.0;

  final WorldData world;
  final ui.Image? image;
  final AtlasController controller;
  final MapViewController view;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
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
    return cell == null ? null : const PlaceInspector().inspect(world, cell);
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
    );
  }

  Widget _narrow(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorldSummary(world: world),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _mapCard(326)),
          const SizedBox(height: 6),
          LayerChipBar(layer: controller.layer, onPick: controller.setLayer),
          const SizedBox(height: 4),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: PlaceSheet(info: _info)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _wide(BuildContext context) {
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
                  WorldSummary(world: world),
                  const SizedBox(height: 14),
                  LayerChipBar(layer: controller.layer, onPick: controller.setLayer, wrap: true),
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
