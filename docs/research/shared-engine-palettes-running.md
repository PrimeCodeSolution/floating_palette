> Superseded by the Flutter-owned window interface. See [the migration guide](../migrations/flutter-owned-windows.md). This document records the earlier custom-view prototype; its backend and runner engine injection have since been removed.

# Shared-engine palettes: runnable macOS slice

Branch: `feat/shared-engine-palettes`, based on `single-engine-multiview-backend` at `db40bcb`, with the existing working-tree progress carried forward.

SDK: Flutter `main`, `ad96ed121a4` (`3.50.0-1.0.pre-520`), Dart `3.15.0-134.0.dev`. The installed SDK was switched at the user's request. Stock engine artifacts are used; no utility-engine fork or local-engine flags are needed.

## Run

```sh
flutter config --enable-windowing
cd floating_palette/example
flutter run -d macos
```

Windowing is a Flutter configuration setting on this revision; `flutter run --enable-windowing` is not accepted. The default `main.dart` now starts the shared-engine example. The other example screens remain in the repository but are not part of this entry point.

## Implemented path

1. `AppDelegate` starts one headless FlutterEngine, supplies it to FloatingPalettePlugin, and registers plugins once.
2. The Dart entry point creates the upstream host WindowController, which enables native multi-view before palette creation.
3. `SharedPaletteViews` installs the backend and mounts the host plus plugin-created Views under one ViewCollection.
4. `window.createShared` constructs the existing custom KeyablePanel and a public FlutterViewController attached to the host engine. It returns a view ID, without allocating another engine.
5. After mounting the View, the backend registers it with existing native services. Native panels remain independent of the host window, with nonactivating style and all-Spaces behavior.
6. Cooldown hides/unregisters input, unmounts the Dart View, then releases its native controller and closes the panel. Failed registration removes the pending view/panel.

The macOS `window.create` engine-per-palette implementation has been removed and returns SHARED_ENGINE_REQUIRED. The Windows implementation and old isolate-oriented Dart runner utilities have not been migrated. The demonstration bypasses those utilities and shares a normal ValueNotifier directly across the three widget subtrees.

The example opens two persistent palettes with separate hide buttons, a shared counter, and host controls to destroy and recreate the views. Bootstrap sets the counter to 1 so the debug log can confirm all three surfaces rebuilt from the same notifier. The implicit view 0 is not mounted; the status counts the three explicit window views.

## Validation and limits

- macOS debug build and cold launch succeeded on stock main; native palette view IDs were returned and registered.
- Plugin tests: 417 passed, including three new shared-engine lifecycle tests (two views without create-engine commands, unmount-before-destroy isolation, registration failure rollback/retry).
- Generator tests: 15 passed. Generator source and analyzer/source_gen constraints were updated for the SDK's newer test dependencies.
- Targeted analysis of the adapter, entry points, generator, and new tests passed.
- Hot reload succeeded. Hot restart crashed in Flutter's managed host-window cleanup: FlutterWindowController.closeAllWindows disposes the host FlutterViewController before closing its key window, then FlutterWindowOwner.windowDidResignKey reads the detached controller's viewIdentifier. The crash report was example-2026-11-11-012002.ips. Use a cold relaunch for now; resetShared cleanup is present but cannot run if the engine crashes before the new Dart entry point.
- Full focused text entry/IME, global palette self/messaging APIs, automatic content sizing, native-close cleanup, and sustained cross-app lifecycle are not yet validated or migrated. This is a working creation/rendering slice, not a completed replacement for all old example features.
- Existing glass shader dependencies produce SkSL compatibility warnings during builds, while the app launches with Impeller. Existing legacy Quill screens also need a dependency migration before importing them on this SDK.

## Native startup window fix

Removed the legacy MainFlutterWindow and mainFlutterWindow outlet from MainMenu.xib. The nib now creates only the menus; Dart WindowController creates the sole host window. The earlier setIsVisible override did not reliably prevent AppKit from ordering the empty nib window onscreen. A debug startup assertion now rejects a legacy MainFlutterWindow. Rebuilt successfully and cold-launched; the native Window menu contains only Shared engine palettes.
