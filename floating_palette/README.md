# floating_palette

Optional native effects for Flutter-owned windows. Flutter owns creation, views, parenting, focus, content sizing and destruction. This package decorates a window without adding another window lifecycle.

## Requirements

This branch targets Flutter main `ad96ed121a` (`3.50.0-1.0.pre-520`) and its matching stock engine. Enable windowing with `flutter config --enable-windowing`. The Flutter windowing interface is experimental; this branch is not a stable-channel/pub.dev release.

Native effects currently support macOS. Flutter itself determines which window types work on each desktop platform. Using PaletteSurface on an unsupported platform reports an explicit unsupported-effects error.

## Interface

`floating_palette.dart` exports two types:

- `PaletteSurface`: a widget placed inside a Flutter `Window`. It finds the enclosing controller through Flutter's `WindowScope`.
- `WindowEffects`: immutable decoration with `cornerRadius`, `blur`, `shadow`, `alwaysOnTop` and `clickThrough` options.

```dart
// Flutter's current experimental import paths on the pinned SDK.
// ignore_for_file: implementation_imports, invalid_use_of_internal_member
import 'package:flutter/widgets.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:floating_palette/floating_palette.dart';

// Inside an app that owns the parent and the Flutter WindowRegistry:
final satellite = SatelliteWindowController.shrinkWrap(
  parent: hostController,
  initialPositioner: const WindowPositioner(offset: Offset(220, 0)),
);
final entry = WindowEntry(
  controller: satellite,
  builder: (_) => PaletteSurface(
    effects: const WindowEffects(blur: true),
    child: MyPalette(onClose: satellite.destroy),
  ),
);
registry.register(entry);
// Your Flutter controller delegate unregisters the entry when destroyed.
```

Use one PaletteSurface per window. Changing its effects updates the same native attachment. Removing it restores the native properties it changed, while leaving the window alive. Window closure releases effects through a native notification; the plugin never replaces Flutter's native delegate. It does not create windows, reparent satellites, override focus policy, change geometry, or inject views into the engine.

`alwaysOnTop` requests the native floating level. It does not detach the window from its Flutter parent or change Spaces/activation behavior. `clickThrough` makes the whole window ignore mouse input; provide a control outside that window if users need to turn it off again. Blur uses macOS NSVisualEffectView with the HUD material and follows activation state. Content backgrounds must allow transparency for the blur to be visible.

## State, input and sizing

Pass normal Dart objects and callbacks to window content. Share a ValueNotifier, provider or another state object above/between the windows. Pass results through callbacks or Completers; no serialization or generated palette entry point is needed.

Use Flutter's native window context and standard widgets for focus and text input. Use `.shrinkWrap(resizable: false)` window controllers and content-sized widget layouts for automatic growth and shrinkage. In the example, MaterialApp.builder supplies a shrink-wrapped root with a fixed content width and Column(mainAxisSize: MainAxisSize.min); a full-window Scaffold or Navigator would instead request the maximum bounds. Close a window through its Flutter controller, unregister its WindowEntry through Flutter's registry/delegate, and dispose your Dart state according to its owner.

Attached satellites follow their parent and hide on application deactivation according to Flutter's semantics. Independent cross-application nonactivating utility panels are not implemented by this new path. The plugin does not silently detach satellites to imitate them.

## Additional desktop capabilities

`floating_palette_advanced.dart` additionally exposes the existing standalone `TextSelectionMonitor` and `SelectedText` for macOS accessibility-based selection monitoring. This capability does not own or identify a palette. It retains its existing explicit permission/request and dispose interface. Other legacy effects such as custom-path Liquid Glass, capture textures and snapping remain in the legacy interface pending focused migrations; they are not advertised as part of PaletteSurface.

## Running and validation

Run the example with `flutter run -d macos` in `floating_palette/example`. It opens two content-sized Flutter satellite windows with a shared counter, independent text fields, content growth, native blur updates, and close/reopen controls. No code generation is required.

Run package tests with `flutter test` in this directory. Effects transport tests verify identity isolation, update ordering, pending-attachment disposal and error recovery. The old service tests remain as migration coverage; they do not certify the new native effects interface.

See [the migration guide](../docs/migrations/flutter-owned-windows.md) for the legacy interface and current runtime limitations.
