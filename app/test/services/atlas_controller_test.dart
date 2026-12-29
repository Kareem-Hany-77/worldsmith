import 'package:app/models/cell_position.dart';
import 'package:app/models/map_layer.dart';
import 'package:app/services/atlas_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts on biomes with nothing selected', () {
    final c = AtlasController();
    expect(c.layer, MapLayer.biomes);
    expect(c.selected, isNull);
  });

  test('changes notify only when something changed', () {
    final c = AtlasController();
    var calls = 0;
    c.addListener(() => calls++);
    c.setLayer(MapLayer.biomes);
    c.setLayer(MapLayer.relief);
    c.select(const CellPosition(3, 4));
    c.select(const CellPosition(3, 4));
    c.clearSelection();
    c.clearSelection();
    expect(calls, 3);
  });

  test('realms are shown by default and can be toggled', () {
    final c = AtlasController();
    var calls = 0;
    c.addListener(() => calls++);
    expect(c.showRealms, isTrue);
    c.toggleRealms();
    expect(c.showRealms, isFalse);
    expect(calls, 1);
  });
}
