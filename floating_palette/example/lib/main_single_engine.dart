// Flutter windowing is experimental on the pinned main SDK.
// ignore_for_file: invalid_use_of_internal_member, implementation_imports, deprecated_member_use
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:floating_palette/floating_palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Invisible anchor window that owns utility palettes so they survive closing
  // the document window.
  final anchor = WindowController(
    size: const Size(1, 1),
    title: 'Palette anchor',
  );
  unawaited(PaletteWindows.keepHidden(anchor));

  final host = WindowController(
    size: const Size(720, 560),
    title: 'Flutter-owned palettes',
  );
  runWidget(
    WindowManager(
      initialWindows: [
        WindowEntry(
          controller: anchor,
          builder: (_) => const SizedBox.shrink(),
        ),
        WindowEntry(
          controller: host,
          builder: (_) => MaterialApp(
            home: _Host(host: host, anchor: anchor),
          ),
        ),
      ],
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host({required this.host, required this.anchor});
  final WindowController host;
  final WindowController anchor;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final _semantics = WidgetsBinding.instance.ensureSemantics();
  final counter = ValueNotifier<int>(0);
  final effects = ValueNotifier(
    const WindowEffects(blur: true, alwaysOnTop: true),
  );
  final behavior = ValueNotifier(WindowBehavior.utility);
  final _palettes = <_PaletteEntry>[];

  bool blur = true;
  bool visibleWhenInactive = true;
  bool allSpaces = true;
  bool borderless = true;
  bool detachFromParent = true;
  bool useHiddenAnchor = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPalettes());
  }

  void _syncBehavior() {
    behavior.value = WindowBehavior(
      visibleWhenInactive: visibleWhenInactive,
      allSpaces: allSpaces,
      borderless: borderless,
      detachFromParent: detachFromParent,
    );
  }

  void _openPalettes() {
    final registry = WindowRegistry.of(context);
    final parent = useHiddenAnchor ? widget.anchor : widget.host;
    for (final index in [0, 1]) {
      final name = 'Palette ${index + 1}';
      if (_palettes.any((p) => p.name == name)) continue;

      late final WindowEntry entry;
      late final _PaletteEntry record;
      final controller = SatelliteWindowController.shrinkWrap(
        parent: parent,
        title: name,
        initialPositioner: WindowPositioner(
          offset: Offset(index == 0 ? -220 : 220, 0),
        ),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 650),
        delegate: _SatelliteDelegate(
          onDestroyed: () {
            registry.unregister(entry);
            if (mounted) setState(() => _palettes.remove(record));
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
          builder: (_, fx, _) => ValueListenableBuilder<WindowBehavior>(
            valueListenable: behavior,
            builder: (_, bh, _) => PaletteSurface(
              effects: fx,
              behavior: bh,
              child: _PaletteContent(
                name: name,
                counter: counter,
                onHide: () => _setHidden(record, true),
                onClose: controller.destroy,
              ),
            ),
          ),
        ),
      );
      record = _PaletteEntry(name: name, entry: entry, controller: controller);
      _palettes.add(record);
      registry.register(entry);
      debugPrint(
        '[FlutterWindows] opened $name view=${controller.rootView.viewId} parent=${controller.parent.rootView.viewId} anchor=$useHiddenAnchor',
      );
    }
    setState(() {});
  }

  Future<void> _setHidden(_PaletteEntry p, bool hidden) async {
    if (p.controller.isDestroyed) return;
    if (hidden) {
      await PaletteWindows.hide(p.controller);
    } else {
      await PaletteWindows.show(p.controller);
    }
    if (mounted) setState(() => p.hidden = hidden);
  }

  void _closePalettes() {
    for (final p in List<_PaletteEntry>.of(_palettes)) {
      p.controller.destroy();
    }
  }

  @override
  void dispose() {
    _semantics.dispose();
    counter.dispose();
    effects.dispose();
    behavior.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flutter-owned palettes')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: SizedBox(
          width: 520,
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
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton(
                    onPressed: _openPalettes,
                    child: const Text('Open palettes'),
                  ),
                  OutlinedButton(
                    onPressed: _closePalettes,
                    child: const Text('Close palettes'),
                  ),
                  for (final p in _palettes)
                    OutlinedButton(
                      onPressed: () => _setHidden(p, !p.hidden),
                      child: Text(
                        p.hidden ? 'Show ${p.name}' : 'Hide ${p.name}',
                      ),
                    ),
                ],
              ),
              const Divider(height: 24),
              SwitchListTile(
                dense: true,
                title: const Text('Native background blur'),
                value: blur,
                onChanged: (v) {
                  setState(() => blur = v);
                  effects.value = WindowEffects(blur: v, alwaysOnTop: true);
                },
              ),
              SwitchListTile(
                dense: true,
                title: const Text('Stay visible when app is inactive'),
                value: visibleWhenInactive,
                onChanged: (v) {
                  setState(() => visibleWhenInactive = v);
                  _syncBehavior();
                },
              ),
              SwitchListTile(
                dense: true,
                title: const Text('All Spaces & over full-screen apps'),
                value: allSpaces,
                onChanged: (v) {
                  setState(() => allSpaces = v);
                  _syncBehavior();
                },
              ),
              SwitchListTile(
                dense: true,
                title: const Text('Borderless (drag by background)'),
                value: borderless,
                onChanged: (v) {
                  setState(() => borderless = v);
                  _syncBehavior();
                },
              ),
              SwitchListTile(
                dense: true,
                title: const Text('Detach from parent after first frame'),
                value: detachFromParent,
                onChanged: (v) {
                  setState(() => detachFromParent = v);
                  _syncBehavior();
                },
              ),
              SwitchListTile(
                dense: true,
                title: const Text('Parent to hidden anchor (on next open)'),
                subtitle: const Text(
                  'Close this window to verify palettes survive.',
                ),
                value: useHiddenAnchor,
                onChanged: (v) => setState(() => useHiddenAnchor = v),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PaletteEntry {
  _PaletteEntry({
    required this.name,
    required this.entry,
    required this.controller,
  });
  final String name;
  final WindowEntry entry;
  final SatelliteWindowController controller;
  bool hidden = false;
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
    required this.onHide,
    required this.onClose,
  });
  final String name;
  final ValueNotifier<int> counter;
  final VoidCallback onHide;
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: widget.onHide,
                      child: const Text('Hide (keep state)'),
                    ),
                    TextButton(
                      onPressed: widget.onClose,
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
