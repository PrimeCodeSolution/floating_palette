# Flutter-owned palettes example

```sh
flutter config --enable-windowing
cd floating_palette/example
flutter run -d macos
```

Uses the pinned Flutter main SDK documented in the package README. The default entry point creates a Flutter WindowManager, a host WindowController and two SatelliteWindowController.shrinkWrap windows.

- All windows share a ValueNotifier through ordinary Dart references.
- Text input uses standard Flutter TextFields.
- More/Less content exercises Flutter's native content sizing.
- Close either satellite through its title bar or its content button; the delegate removes its WindowEntry. Reopen through the host.
- Toggle native blur on the host to update both PaletteSurface decorations.
- Move the host to see Flutter keep its satellites attached.

The native runner creates one headless engine and registers plugins once. MainMenu.xib contains only menus. No custom panel/view creation, legacy PaletteHost initialization, engine injection, code generation, or palette messaging is used.

Older screens and palette_setup files are retained with explicit legacy imports for reference. They are not part of the default app and require migration before using the new interface.
