import 'package:flutter/foundation.dart';

import '../models/cell_position.dart';
import '../models/map_layer.dart';

/// What the atlas screen is currently showing: the map layer, whether the realms
/// are drawn, and the cell the person tapped.
class AtlasController extends ChangeNotifier {
  MapLayer _layer = MapLayer.biomes;
  CellPosition? _selected;
  bool _showRealms = true;

  MapLayer get layer => _layer;
  CellPosition? get selected => _selected;
  bool get showRealms => _showRealms;

  void toggleRealms() {
    _showRealms = !_showRealms;
    notifyListeners();
  }

  void setLayer(MapLayer layer) {
    if (layer == _layer) return;
    _layer = layer;
    notifyListeners();
  }

  void select(CellPosition cell) {
    if (cell == _selected) return;
    _selected = cell;
    notifyListeners();
  }

  void clearSelection() {
    if (_selected == null) return;
    _selected = null;
    notifyListeners();
  }
}
