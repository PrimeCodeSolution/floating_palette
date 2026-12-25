// Flutter windowing is experimental on the pinned main SDK.
// ignore_for_file: implementation_imports, invalid_use_of_internal_member
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_macos.dart';

/// Native visibility helpers for Flutter-owned windows (macOS).
///
/// Hiding keeps the Flutter view, controller and widget state alive.
abstract final class PaletteWindows {
  static const _channel = MethodChannel('floating_palette/window_effects');

  /// Orders the window out without destroying it.
  static Future<void> hide(BaseWindowController controller) =>
      _invoke('hide', controller);

  /// Shows a hidden window without activating the application.
  static Future<void> show(BaseWindowController controller) =>
      _invoke('show', controller);

  /// Keeps the window permanently hidden, also after Flutter shows it on its
  /// first frame. Use for an invisible anchor that owns utility palettes, so
  /// they survive document windows closing.
  static Future<void> keepHidden(BaseWindowController controller) =>
      _invoke('keepHidden', controller);

  static Future<void> _invoke(String method, BaseWindowController controller) {
    if (controller is! BaseWindowControllerMacOS) {
      throw UnsupportedError('PaletteWindows currently requires macOS.');
    }
    return _channel.invokeMethod<void>(method, {
      'token': 'visibility',
      'viewId': controller.rootView.viewId,
      'windowHandle':
          (controller as BaseWindowControllerMacOS).windowHandle.address,
    });
  }
}
