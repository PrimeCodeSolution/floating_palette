import 'package:flutter/widgets.dart';

/// Abstract seam for the single-engine multi-view backend.
///
/// The host installs SharedPaletteViews before showing palettes. Native palette
/// views attach to the host engine, and each is mounted once in the shared
/// widget tree. This interface keeps experimental Flutter types out of callers.
abstract class SingleEngineBackend {
  static SingleEngineBackend? _instance;

  /// The installed backend, or null when running the legacy
  /// backend. macOS requires the host to install one before creating palettes.
  static SingleEngineBackend? get instance => _instance;

  /// Whether a single-engine backend has been installed and is usable.
  static bool get isAvailable => _instance != null;

  /// Installs a concrete backend. Called once at startup by the host app when
  /// building against the custom engine. Passing null clears it.
  static void install(SingleEngineBackend? backend) {
    _instance = backend;
  }

  /// Creates the palette as a [FlutterView] of the shared engine and returns
  /// its `viewId`. The host then sends `window.register {id, viewId}` to native
  /// so the stateless services can drive the resulting `NSPanel`.
  ///
  /// [builder] produces the palette's widget subtree — the same widget the
  /// `paletteMain` entrypoint would run in engine-per-window mode.
  Future<int> createPaletteView({
    required String id,
    required WidgetBuilder builder,
    Size? preferredSize,
    BoxConstraints? preferredConstraints,
    String? title,
  });

  /// Tears down the palette's view from the shared engine. Must NOT shut down
  /// the shared engine.
  Future<void> destroyPaletteView(String id);
}
