import '../models/forge_settings.dart';

/// The command that makes the chosen world, to run in the engine folder.
class ForgeCommand {
  const ForgeCommand();

  static const outputPath = '../engine/output/world.json';

  String build(ForgeSettings s) {
    final land = (s.landPercent / 100).toStringAsFixed(2);
    return 'python main.py export ${_seedArg(s.seed)} $land --size ${s.size.cliName}';
  }

  /// A seed with spaces or odd characters is put in quotes; an empty one falls
  /// back to the engine's own default.
  String _seedArg(String seed) {
    final trimmed = seed.trim();
    if (trimmed.isEmpty) return 'worldsmith';
    if (RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(trimmed)) return trimmed;
    return '"${trimmed.replaceAll('"', '')}"';
  }
}
