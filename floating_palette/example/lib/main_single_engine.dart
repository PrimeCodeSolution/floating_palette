// Flutter windowing is experimental on the pinned main SDK.
// ignore_for_file: invalid_use_of_internal_member, implementation_imports, deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:floating_palette/floating_palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final host = WindowController(
    size: const Size(720, 480),
    title: 'Flutter-owned palettes',
  );
  runWidget(
    WindowManager(
      initialWindows: [
        WindowEntry(
          controller: host,
          builder: (_) => MaterialApp(home: _Host(controller: host)),
        ),
      ],
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host({required this.controller});
  final WindowController controller;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final _semantics = WidgetsBinding.instance.ensureSemantics();
  final counter = ValueNotifier<int>(0);
  final effects = ValueNotifier(const WindowEffects(blur: true));
  final _palettes = <WindowEntry>[];
  bool blur = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPalettes());
  }

  void _openPalettes() {
    final registry = WindowRegistry.of(context);
    for (final index in [0, 1]) {
      final name = 'Palette ${index + 1}';
      if (_palettes.any(
        (entry) =>
            (entry.controller as SatelliteWindowController).title == name,
      )) {
        continue;
      }
      late final WindowEntry entry;
      final controller = SatelliteWindowController.shrinkWrap(
        parent: widget.controller,
        title: name,
        initialPositioner: WindowPositioner(
          offset: Offset(index == 0 ? -220 : 220, 0),
        ),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 650),
        delegate: _SatelliteDelegate(
          onDestroyed: () {
            registry.unregister(entry);
            if (mounted) setState(() => _palettes.remove(entry));
          },
        ),
      );
      controller.addListener(() {
        if (!controller.isDestroyed) {
          debugPrint(
            '[FlutterWindows] $name size=${controller.contentSize} view=${controller.rootView.viewId}',
          );
        }
      });
      entry = WindowEntry(
        controller: controller,
        builder: (_) => ValueListenableBuilder<WindowEffects>(
          valueListenable: effects,
          builder: (_, value, _) => PaletteSurface(
            effects: value,
            child: _PaletteContent(
              name: name,
              counter: counter,
              onClose: controller.destroy,
            ),
          ),
        ),
      );
      _palettes.add(entry);
      registry.register(entry);
      debugPrint(
        '[FlutterWindows] opened $name view=${controller.rootView.viewId} parent=${controller.parent.rootView.viewId}',
      );
    }
    setState(() {});
  }

  void _closePalettes() {
    for (final entry in List<WindowEntry>.of(_palettes)) {
      entry.controller.destroy();
    }
  }

  @override
  void dispose() {
    _semantics.dispose();
    counter.dispose();
    effects.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flutter-owned palettes')),
    body: Center(
      child: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_palettes.length} palettes · one engine · shared Dart state',
            ),
            const SizedBox(height: 12),
            _Counter(value: counter, label: 'Host'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: [
                FilledButton(
                  onPressed: _openPalettes,
                  child: const Text('Open palettes'),
                ),
                OutlinedButton(
                  onPressed: _closePalettes,
                  child: const Text('Close palettes'),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('Native background blur'),
              value: blur,
              onChanged: (value) {
                setState(() => blur = value);
                effects.value = WindowEffects(blur: value);
              },
            ),
            const Text(
              'Palettes follow this window and hide with the app.\nGrow either palette or close it independently.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

class _SatelliteDelegate with SatelliteWindowControllerDelegate {
  _SatelliteDelegate({required this.onDestroyed});
  final VoidCallback onDestroyed;
  @override
  void onWindowDestroyed() => onDestroyed();
}

class _Counter extends StatelessWidget {
  const _Counter({required this.value, required this.label});
  final ValueNotifier<int> value;
  final String label;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: value,
    builder: (_, count, _) {
      debugPrint('[FlutterWindows] $label counter=$count');
      return FilledButton(
        onPressed: () => value.value++,
        child: Text('Shared counter: $count'),
      );
    },
  );
}

class _PaletteContent extends StatefulWidget {
  const _PaletteContent({
    required this.name,
    required this.counter,
    required this.onClose,
  });
  final String name;
  final ValueNotifier<int> counter;
  final VoidCallback onClose;
  @override
  State<_PaletteContent> createState() => _PaletteContentState();
}

class _PaletteContentState extends State<_PaletteContent> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark),
    builder: (context, _) => Align(
      widthFactor: 1,
      heightFactor: 1,
      alignment: Alignment.topLeft,
      child: Material(
        color: const Color(0x66323a55),
        child: SizedBox(
          width: 330,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.name, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 12),
                _Counter(value: widget.counter, label: widget.name),
                const SizedBox(height: 12),
                const TextField(
                  decoration: InputDecoration(labelText: 'Type here'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => expanded = !expanded);
                  },
                  child: Text(expanded ? 'Less content' : 'More content'),
                ),
                if (expanded)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Text('Flutter resizes this window to its content.'),
                  ),
                TextButton(
                  onPressed: widget.onClose,
                  child: const Text('Close this palette'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
