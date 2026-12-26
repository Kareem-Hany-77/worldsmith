import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/world_data.dart';

/// Reads a world.json that is bundled with the app.
class WorldLoader {
  const WorldLoader();

  static const sampleAsset = 'assets/world.json';

  Future<WorldData> loadAsset([String path = sampleAsset]) async {
    final text = await rootBundle.loadString(path);
    return parse(text);
  }

  WorldData parse(String text) {
    return WorldData.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }
}
