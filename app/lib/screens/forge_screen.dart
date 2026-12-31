import 'dart:math';

import 'package:flutter/material.dart';

import '../models/atlas_palette.dart';
import '../models/forge_settings.dart';
import '../models/map_size.dart';
import '../services/atlas_text.dart';
import '../services/forge_command.dart';
import '../services/seed_roller.dart';
import '../services/world_file_reader.dart';
import '../services/world_session.dart';
import '../widgets/forge_button.dart';
import '../widgets/forge_command_box.dart';
import '../widgets/forge_field_label.dart';
import '../widgets/forge_seed_field.dart';
import '../widgets/layer_chip.dart';

/// Pick a seed, land share and size; the screen shows the engine command that
/// makes that world, and opens the file it writes.
class ForgeScreen extends StatefulWidget {
  const ForgeScreen({super.key, required this.session, required this.onOpened});

  final WorldSession session;
  final VoidCallback onOpened;

  @override
  State<ForgeScreen> createState() => _ForgeScreenState();
}

class _ForgeScreenState extends State<ForgeScreen> {
  final Random _random = Random();
  final TextEditingController _seed = TextEditingController(text: const ForgeSettings().seed);
  final TextEditingController _path = TextEditingController(text: ForgeCommand.outputPath);
  ForgeSettings _settings = const ForgeSettings();
  String? _message;

  @override
  void dispose() {
    _seed.dispose();
    _path.dispose();
    super.dispose();
  }

  void _roll() {
    final seed = const SeedRoller().roll(_random);
    _seed.text = seed;
    setState(() => _settings = _settings.copyWith(seed: seed));
  }

  Future<void> _open() async {
    try {
      final text = await const WorldFileReader().read(_path.text);
      widget.session.openText(text);
      if (!mounted) return;
      setState(() => _message = null);
      widget.onOpened();
    } on WorldFileException catch (e) {
      setState(() => _message = e.message);
    } catch (_) {
      setState(() => _message = 'That file is not a Worldsmith world.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
          children: [
            Text('NEW WORLD', style: AtlasText.label(p.softInk)),
            const SizedBox(height: 2),
            Text('Forge a world', style: AtlasText.display(p.ink, size: 32)),
            const SizedBox(height: 20),
            const ForgeFieldLabel('SEED'),
            const SizedBox(height: 6),
            ForgeSeedField(
              controller: _seed,
              onChanged: (v) => setState(() => _settings = _settings.copyWith(seed: v)),
              onRoll: _roll,
            ),
            const SizedBox(height: 18),
            ForgeFieldLabel('LAND', trailing: '${_settings.landPercent}% land'),
            Slider(
              value: _settings.landPercent.toDouble(),
              min: ForgeSettings.minLand.toDouble(),
              max: ForgeSettings.maxLand.toDouble(),
              divisions: ForgeSettings.maxLand - ForgeSettings.minLand,
              activeColor: p.leafGold,
              inactiveColor: p.track,
              onChanged: (v) => setState(() => _settings = _settings.copyWith(landPercent: v.round())),
            ),
            Row(
              children: [
                Text('Archipelago', style: AtlasText.italic(p.softInk, size: 11.5)),
                const Spacer(),
                Text('Pangaea', style: AtlasText.italic(p.softInk, size: 11.5)),
              ],
            ),
            const SizedBox(height: 18),
            const ForgeFieldLabel('MAP SIZE'),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final s in MapSize.values)
                  LayerChip(
                    label: s.label,
                    selected: s == _settings.size,
                    onTap: () => setState(() => _settings = _settings.copyWith(size: s)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const ForgeFieldLabel('1. RUN THIS IN THE ENGINE FOLDER'),
            const SizedBox(height: 6),
            ForgeCommandBox(command: const ForgeCommand().build(_settings)),
            const SizedBox(height: 18),
            const ForgeFieldLabel('2. OPEN THE WORLD IT MADE'),
            const SizedBox(height: 6),
            TextField(
              controller: _path,
              style: AtlasText.body(p.ink, size: 13),
              cursorColor: p.leafGold,
              decoration: InputDecoration(
                filled: true,
                fillColor: p.card,
                isDense: true,
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: p.line)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: p.leafGold, width: 1.5)),
              ),
            ),
            const SizedBox(height: 10),
            ForgeButton(label: 'OPEN WORLD', onTap: _open),
            if (_message != null) ...[
              const SizedBox(height: 10),
              Text(_message!, style: AtlasText.italic(const Color(0xFFB0432F), size: 12.5)),
            ],
          ],
        ),
      ),
    );
  }
}
