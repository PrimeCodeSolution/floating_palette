# Migration to Flutter-owned windows

The user-approved direction is to build on Flutter windowing, with a small optional native effects interface. This is an intentional breaking change on the feature branch; the published old package is not being updated or released here.

## Ownership

Flutter now owns window controllers, native windows, views, registry, focus, sizing and destruction. The application owns its Dart state and Flutter controller delegates. The plugin owns only effect attachments and resources it adds to an existing window.

The default public interface is PaletteSurface + WindowEffects. Import Flutter windowing types directly from Flutter's experimental windowing libraries on the pinned SDK. The default native path has its own effects channel and does not initialize the old service stack. Old native services initialize only when a legacy command arrives.

The custom shared-view backend implementation has been removed. The runner no longer injects its engine into the plugin. Legacy native window creation and custom shared-view creation are disabled and report migration errors. The plugin does not replace Flutter's native delegate, close the borrowed window, or unregister its view.

## Replacements

| Previous interface | New usage |
| --- | --- |
| PaletteHost / generated Palettes | Flutter WindowManager / WindowRegistry / widget builders |
| PaletteController window lifetime | Flutter window controller and delegate |
| paletteMain / initPaletteEngine | Ordinary window widget subtree |
| PaletteContext.current / PaletteSelf | Flutter WindowScope or an explicit controller |
| Host/palette messages and typed serialization | Dart callbacks, notifier/stream/state references |
| showAndWait / serialized results | Callback or Completer owned by the caller |
| SizeReporter and global FFI sizing flags | Flutter content-sized controller and widget constraints |
| Per-palette focus/lifecycle overrides | Flutter focus, TextField and window activation semantics |
| Native decoration commands by string palette ID | PaletteSurface with immutable WindowEffects |

The old exports live in floating_palette_legacy.dart and floating_palette_legacy_advanced.dart so existing source can be inspected/migrated without mixing those types into the new default interface. These are archived interfaces, not a second working window backend: legacy window creation is disabled in this native plugin. Old example screens explicitly import them, and their dependencies may require further updates on Flutter main.

## Preserved advanced capabilities

TextSelectionMonitor and SelectedText remain available through floating_palette_advanced.dart as an independent desktop capability. Custom-path glass, snapping, transforms, background capture and native keyboard capture remain in legacy source until separately migrated to small interfaces attached to Flutter controllers. Basic native blur, corners, shadow, floating level and click-through are available now.

## Scope

The default demo uses attached satellites. Independent cross-app panels have different semantics and remain unsupported by this new path; no parent detachment workaround is performed. Native effects are currently macOS-only. A pinned experimental Flutter SDK remains necessary.

## Validation record

The stock-main macOS debug app built and launched with one host and two Flutter-owned satellite windows. All 421 package tests passed, including effects attachment isolation, update/dispose ordering and error recovery. Targeted Dart analysis passed.

The live debug-service smoke check verified shared notifier values across all three windows, per-window Flutter shrinkWrap growth and shrinkage, native effect updates without replacing attachments, independent close/reopen, and cleanup of both satellites while retaining the host. Flutter resized content from 330x239 to 330x331 without a custom reporter, FFI sizing, or explicit setSize call.

The smoke driver is tools/windowing_smoke.dart. Run it with the HTTP VM service URL printed by flutter run:

```sh
dart run tools/windowing_smoke.dart http://127.0.0.1:PORT/TOKEN=/
```

It calls the real app callbacks through the VM debug API and pumps scheduled frames while the test app is inactive. Flutter satellites intentionally hide on deactivation; an earlier background check mistook deferred frames for a content-sizing failure. No lifecycle override or forced-frame loop is installed in the application itself.

The content uses MaterialApp.builder, a shrink-wrapped root, a bounded width, and Column(mainAxisSize: MainAxisSize.min). A full-window Scaffold/Navigator layout would request the maximum available size. Use resizable: false (the shrinkWrap default) to continue following content after the first frame.

The previous prototype hit an upstream managed-window hot-restart crash. Active-key-window hot restart remains unverified for the final default path; cold relaunch is the reliable workflow for this experimental SDK. Existing legacy shader dependencies still produce SkSL warnings while the app runs with Impeller. Native effects remain macOS-only; independent cross-app panels are not part of this satellite implementation.
