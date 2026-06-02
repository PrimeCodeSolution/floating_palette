// EXCLUDED FROM ANALYSIS (see analysis_options.yaml) and NOT imported by the
// package itself — only by a host app built against the custom engine.
//
// This is the ONLY file that imports Flutter's experimental windowing API.
// Those symbols (`UtilityWindowController`, `UtilityWindow`, `WindowRegistry`,
// `WindowEntry`, `isWindowingEnabled`) exist only on a custom engine that ships
// the `utility` window archetype. Because the package never imports this file,
// the published package compiles and analyzes cleanly on stable Flutter; an app
// built against the forked engine imports this file and calls
// [installSingleEngineBackend] at startup.
//
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'package:flutter/widgets.dart';
import 'package:flutter/src/foundation/_features.dart' show isWindowingEnabled;
import 'package:flutter/src/widgets/_window.dart';

import 'single_engine_backend.dart';

/// Installs the single-engine backend, wiring palette creation to the shared
/// engine's `utility` window archetype.
///
/// Only call this when running against the custom engine with windowing enabled.
/// Returns true if installed, false if windowing is unavailable (in which case
/// the legacy engine-per-window path remains in effect).
bool installSingleEngineBackend(WindowRegistry registry) {
  if (!isWindowingEnabled) {
    return false;
  }
  SingleEngineBackend.install(_UtilityWindowBackend(registry));
  return true;
}

class _UtilityWindowBackend implements SingleEngineBackend {
  _UtilityWindowBackend(this._registry);

  final WindowRegistry _registry;
  final Map<String, _PaletteViewEntry> _entries = <String, _PaletteViewEntry>{};

  @override
  Future<int> createPaletteView({
    required String id,
    required WidgetBuilder builder,
    Size? preferredSize,
    BoxConstraints? preferredConstraints,
    String? title,
  }) async {
    final UtilityWindowController controller = UtilityWindowController(
      preferredSize: preferredSize,
      preferredConstraints: preferredConstraints,
      title: title ?? id,
    );

    final WindowEntry entry = WindowEntry(controller: controller, builder: builder);
    _registry.register(entry);
    _entries[id] = _PaletteViewEntry(controller: controller, entry: entry);

    return controller.rootView.viewId;
  }

  @override
  Future<void> destroyPaletteView(String id) async {
    final _PaletteViewEntry? e = _entries.remove(id);
    if (e == null) {
      return;
    }
    // Remove the View from the shared tree, then destroy the window. The shared
    // engine is never shut down here.
    _registry.unregister(e.entry);
    e.controller.destroy();
  }
}

class _PaletteViewEntry {
  _PaletteViewEntry({required this.controller, required this.entry});

  final UtilityWindowController controller;
  final WindowEntry entry;
}
