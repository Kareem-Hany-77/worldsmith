import 'package:flutter/material.dart';

import '../models/realm_info.dart';
import 'marker_label.dart';

/// A realm's capital: a gold dot with the realm's name beneath it. Meant to be
/// placed by its centre; it keeps its size on screen however far you zoom.
class RealmMarker extends StatelessWidget {
  const RealmMarker({super.key, required this.realm, required this.zoom, required this.night});

  static const width = 180.0;
  static const height = 44.0;

  final RealmInfo realm;
  final double zoom;
  final bool night;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.scale(
        scale: 1 / zoom,
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4B45C),
                  shape: BoxShape.circle,
                  border: Border.all(color: realm.color, width: 2.5),
                  boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 3, offset: Offset(0, 1))],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: height / 2 + 8,
                child: Center(child: MarkerLabel(text: realm.name, night: night, capital: true)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
