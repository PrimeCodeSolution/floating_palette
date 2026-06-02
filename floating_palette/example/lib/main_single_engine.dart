// Single-engine multi-view entry point for the floating_palette example.
//
// Proves the package's single-engine path end-to-end: the backend is installed
// against the forked engine's `utility` archetype, a real palette is created as
// a FlutterView of the shared engine, registered with native via
// `window.register`, and then driven by the existing stateless services
// (FrameService.setFrame, etc.) — all from ONE engine/isolate.
//
// Run against the forked engine:
//   flutter run -d macos \
//     --local-engine-src-path /Users/kapsi/dev/flutter-engine-fork/flutter/engine/src \
//     --local-engine=host_debug_unopt_arm64 \
//     --local-engine-host=host_debug_unopt_arm64 \
//     -t lib/main_single_engine.dart
// (with `flutter config --enable-windowing` already set)
//
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/_window.dart';

import 'package:floating_palette/floating_palette.dart';
import 'package:floating_palette/src/backend/single_engine_backend_impl.dart';
import 'package:floating_palette/src/runner/palette_runner.dart' show PaletteRegistry;

import 'palettes/demo_palette.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Register palette builders so the single-engine backend can render them
  //    in-process (engine-per-window uses paletteMain instead).
  PaletteRegistry.register('demo', (BuildContext _) => const DemoPalette());

  // 2. Boot the shared engine UI. runWidget (not runApp) + a host RegularWindow
  //    whose tree contains a WindowManager, under which palette utility windows
  //    mount as sibling views.
  runWidget(
    RegularWindow(
      controller: RegularWindowController(
        preferredSize: const Size(720, 520),
        title: 'floating_palette — single-engine',
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: WindowManager(child: const _Host()),
      ),
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String _status = 'initializing…';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    // 3. Install the single-engine backend (registers WindowRegistry-backed
    //    UtilityWindow creation). After this, SingleEngineBackend.isAvailable
    //    is true, so PaletteController routes through it.
    final WindowRegistry registry = WindowRegistry.of(context);
    final bool installed = installSingleEngineBackend(registry);
    setState(() => _status = installed
        ? 'backend installed — initializing palettes…'
        : 'windowing unavailable — single-engine not active');
    if (!installed) return;

    // 4. Initialize the host (bridge/capabilities) and show a real palette.
    //    This flows: warmUp -> _warmUpSingleEngine -> backend.createPaletteView
    //    -> window.register -> WindowStore -> stateless services drive it.
    await PaletteHost.initialize();
    final controller = PaletteHost.instance.palette<void>('demo');

    await controller.show(position: PalettePosition.centerScreen());
    setState(() => _status = 'demo palette shown via single-engine ✓');

    // 5. Prove a stateless service drives the engine-created NSPanel: move it.
    await Future<void>.delayed(const Duration(seconds: 2));
    await controller.move(to: const Offset(120, 120), animate: true);
    setState(() => _status = 'demo palette moved by FrameService ✓ '
        '(stateless services hooked up)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Single-Engine PoC')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_status, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
