import 'package:flutter/widgets.dart';

/// Abstract seam for the single-engine multi-view backend.
///
/// This file is **stable-Flutter safe**: it does NOT import the experimental
/// windowing API (`_window.dart`, `UtilityWindowController`, …). Those symbols
/// only exist on a custom engine that ships the `utility` window archetype.
///
/// To keep the published package compiling on stable Flutter, the package never
/// imports the concrete implementation. Instead the implementation
/// (`single_engine_backend_impl.dart`, which IS excluded from analysis and only
/// builds against the forked engine) is installed at runtime by the host
/// application via [SingleEngineBackend.install]. On stable Flutter nothing
/// installs it, so [isAvailable] is false and the legacy engine-per-window path
/// is used.
abstract class SingleEngineBackend {
  static SingleEngineBackend? _instance;

  /// The installed backend, or null when running the legacy
  /// engine-per-window path (e.g. on stable Flutter).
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
