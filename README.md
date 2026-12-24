# floating_palette

Native effects for Flutter-owned desktop windows. Flutter creates and manages the windows; this plugin adds optional blur, rounded corners, shadows, floating level and click-through behavior.

This branch targets **Flutter main `ad96ed121a`** with experimental windowing enabled. Native effects are currently implemented on macOS.

```sh
flutter config --enable-windowing
cd floating_palette/example
flutter run -d macos
```

The example uses Flutter's `WindowManager`, `WindowRegistry` and content-sized `SatelliteWindowController`. The host and palettes share normal Dart state and callbacks. There are no generated entry points, palette IDs, engine-per-window instances, custom view registration or host/palette message channels in the default path.

Our public interface consists of `PaletteSurface` and immutable `WindowEffects`. Put a surface inside a Flutter `Window`:

```dart
Window(
  controller: satelliteController, // A Flutter controller owned by your app.
  child: PaletteSurface(
    effects: const WindowEffects(blur: true, cornerRadius: 12),
    child: MyPalette(onClose: satelliteController.destroy),
  ),
)
```

Flutter's windowing types are imported from Flutter itself; they are experimental internals on this pinned SDK. See [the complete example](floating_palette/example/lib/main_single_engine.dart) for imports, registry handling and content sizing, and [the package README](floating_palette/README.md) for the interface contract.

The existing generator, annotations, old services and old example screens are retained under explicit legacy imports for migration. They are not used by the default example. [Migration guide](docs/migrations/flutter-owned-windows.md).
