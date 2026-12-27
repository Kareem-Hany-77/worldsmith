import 'package:flutter/foundation.dart';

import '../models/cell_position.dart';
import '../models/map_layer.dart';

/// What the atlas screen is currently showing: the map layer and the cell the
/// person tapped.
class AtlasController extends ChangeNotifier {
  MapLayer _layer = MapLayer.biomes;
  CellPosition? _selected;

  MapLayer get layer => _layer;
  CellPosition? get selected => _selected;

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
