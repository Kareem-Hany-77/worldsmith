import 'package:flutter/material.dart';

import '../models/cell_position.dart';
import '../models/history_event.dart';
import '../models/nav_tab.dart';
import '../services/atlas_controller.dart';
import '../services/map_view_controller.dart';
import '../services/theme_service.dart';
import '../services/world_session.dart';
import '../widgets/atlas_header.dart';
import '../widgets/atlas_nav_bar.dart';
import '../widgets/parchment_background.dart';
import 'atlas_screen.dart';
import 'chronicle_screen.dart';
import 'forge_screen.dart';

/// The frame of the app: header, the three tabs and the bottom bar. Owns what
/// the tabs share, so "See on the map" can move the atlas from the chronicle.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.themeService});

  final ThemeService themeService;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final WorldSession _session = WorldSession();
  final AtlasController _atlas = AtlasController();
  final MapViewController _view = MapViewController();
  NavTab _tab = NavTab.atlas;

  @override
  void initState() {
    super.initState();
    _session.loadSample();
  }

  @override
  void dispose() {
    _session.dispose();
    _atlas.dispose();
    _view.dispose();
    super.dispose();
  }

  void _seeOnMap(HistoryEvent e) {
    final world = _session.world;
    if (world == null) return;
    _session.timeline.pause();
    _session.timeline.setYear(e.year);
    _atlas.select(CellPosition(e.x, e.y));
    setState(() => _tab = NavTab.atlas);
    // The atlas tab is kept alive, so the map can be moved straight away.
    _view.centerOn((e.x + 0.5) / world.width, (e.y + 0.5) / world.height);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ParchmentBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtlasHeader(onToggleTheme: widget.themeService.toggle),
              Expanded(
                child: IndexedStack(
                  index: _tab.index,
                  children: [
                    AtlasScreen(
                      themeService: widget.themeService,
                      session: _session,
                      controller: _atlas,
                      view: _view,
                    ),
                    ChronicleScreen(session: _session, onSeeOnMap: _seeOnMap),
                    ForgeScreen(
                      session: _session,
                      onOpened: () => setState(() => _tab = NavTab.atlas),
                    ),
                  ],
                ),
              ),
              AtlasNavBar(tab: _tab, onPick: (t) => setState(() => _tab = t)),
            ],
          ),
        ),
      ),
    );
  }
}
