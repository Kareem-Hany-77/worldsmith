import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/history_data.dart';
import '../services/map_view_controller.dart';
import 'realm_marker.dart';
import 'town_marker.dart';

/// Capitals and towns, placed on the map for the given year. Ignores touches.
class MapMarkersLayer extends StatelessWidget {
  const MapMarkersLayer({
    super.key,
    required this.history,
    required this.year,
    required this.view,
    required this.mapSize,
    required this.cellsWide,
    required this.cellsHigh,
  });

  final HistoryData history;
  final int year;
  final MapViewController view;
  final Size mapSize;
  final int cellsWide;
  final int cellsHigh;

  @override
  Widget build(BuildContext context) {
    final night = context.palette.isNight;
    return IgnorePointer(
      child: ValueListenableBuilder<double>(
        valueListenable: view.zoom,
        builder: (context, zoom, _) {
          final alive = history.aliveAt(year);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final r in alive) ...[
                for (final t in r.towns)
                  if (t.founded <= year)
                    _at(t.x, t.y, TownMarker.width, TownMarker.height,
                        TownMarker(town: t, zoom: zoom, night: night)),
              ],
              for (final r in alive)
                _at(r.capitalX, r.capitalY, RealmMarker.width, RealmMarker.height,
                    RealmMarker(realm: r, zoom: zoom, night: night)),
            ],
          );
        },
      ),
    );
  }

  Widget _at(int cx, int cy, double w, double h, Widget child) {
    final x = (cx + 0.5) / cellsWide * mapSize.width;
    final y = (cy + 0.5) / cellsHigh * mapSize.height;
    return Positioned(left: x - w / 2, top: y - h / 2, child: child);
  }
}
