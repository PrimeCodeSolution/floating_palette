import 'package:flutter/services.dart';
import 'window_behavior.dart';
import 'window_effects.dart';

/// Internal transport for borrowing a Flutter window. No lifecycle commands.
class EffectsAttachment {
  EffectsAttachment({required this.viewId, required this.windowHandle})
    : _token = 'surface:${_nextToken++}';

  static const _channel = MethodChannel('floating_palette/window_effects');
  static int _nextToken = 0;
  final int viewId;
  final int windowHandle;
  final String _token;
  Future<void> _pending = Future.value();
  Future<void>? _disposal;
  bool _disposed = false;
  bool _attached = false;

  Future<void> update(
    WindowEffects effects, [
    WindowBehavior behavior = const WindowBehavior(),
  ]) {
    if (_disposed) {
      return Future.error(StateError('Effects attachment disposed'));
    }
    final operation = _pending.then((_) async {
      if (_disposed) return;
      await _channel.invokeMethod<void>('apply', {
        'token': _token,
        'viewId': viewId,
        'windowHandle': windowHandle,
        ...effects.toMap(),
        ...behavior.toMap(),
      });
      _attached = true;
    });
    // A failed update is reported to its caller without poisoning later updates.
    _pending = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> dispose() {
    _disposed = true;
    return _disposal ??= _pending.then((_) async {
      if (!_attached) return;
      await _channel.invokeMethod<void>('detach', {'token': _token});
      _attached = false;
    });
  }
}
