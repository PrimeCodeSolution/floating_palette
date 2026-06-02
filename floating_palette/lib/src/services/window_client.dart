import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;

import '../bridge/service_client.dart';
import '../config/config.dart';

/// Client for WindowService.
///
/// Handles window lifecycle: create, destroy, content.
class WindowClient extends ServiceClient {
  WindowClient(super.bridge);

  @override
  String get serviceName => 'window';

  /// Create a new window.
  ///
  /// Returns the window handle/ID on success.
  Future<String?> create(
    String id, {
    required PaletteAppearance appearance,
    required PaletteSize size,
    String? entryPoint,
    bool keepAlive = false,
  }) async {
    final result = await send<String>('create', windowId: id, params: {
      'id': id,
      'entryPoint': entryPoint ?? 'paletteMain',
      'cornerRadius': appearance.cornerRadius,
      'shadow': appearance.shadow.name,
      'transparent': appearance.transparent,
      'debugBorder': appearance.debugBorder,
      if (appearance.backgroundColor != null)
        'backgroundColor': appearance.backgroundColor!.toARGB32(),
      // Size config - stored on native side for runtime queries
      ...size.toMap(),
      'keepAlive': keepAlive,
    });
    return result;
  }

  /// Register a window created by the shared engine (single-engine mode).
  ///
  /// In single-engine mode the Dart side creates the palette's `NSPanel` via the
  /// engine's `utility` window archetype and passes its [viewId] here so native
  /// can locate the panel and drive it with the stateless services. This is the
  /// single-engine counterpart of [create].
  Future<String?> register(
    String id, {
    required int viewId,
    required PaletteAppearance appearance,
    required PaletteSize size,
    bool keepAlive = false,
  }) async {
    return send<String>('register', windowId: id, params: {
      'id': id,
      'viewId': viewId,
      'cornerRadius': appearance.cornerRadius,
      ...size.toMap(),
      'keepAlive': keepAlive,
    });
  }

  /// Destroy a window.
  Future<void> destroy(String id) async {
    await send<void>('destroy', windowId: id);
  }

  /// Check if a window exists.
  Future<bool> exists(String id) async {
    final result = await send<bool>('exists', windowId: id);
    if (result == null) {
      debugPrint('[WindowClient] exists($id) returned null — using fallback');
      return false;
    }
    return result;
  }

  /// Set the Flutter entry point for a window.
  Future<void> setEntryPoint(String id, String entryPoint) async {
    await send<void>('setEntryPoint', windowId: id, params: {
      'entryPoint': entryPoint,
    });
  }

  // ════════════════════════════════════════════════════════════════════════
  // Events
  // ════════════════════════════════════════════════════════════════════════

  /// Called when a window is created.
  void onCreated(String id, void Function() callback) {
    onWindowEvent(id, 'created', (_) => callback());
  }

  /// Called when a window is destroyed.
  void onDestroyed(String id, void Function() callback) {
    onWindowEvent(id, 'destroyed', (_) => callback());
  }

  /// Called when Flutter content is ready.
  void onContentReady(String id, void Function() callback) {
    onWindowEvent(id, 'contentReady', (_) => callback());
  }
}
