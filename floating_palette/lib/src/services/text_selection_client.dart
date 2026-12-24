import 'package:flutter/foundation.dart' show debugPrint;

import '../bridge/service_client.dart';
import 'text_selection.dart';

/// Internal service client for the native TextSelectionService.
///
/// Not intended for direct public use — see [TextSelectionMonitor] instead.
class TextSelectionClient extends ServiceClient {
  TextSelectionClient(super.bridge);

  @override
  String get serviceName => 'textSelection';

  /// Check whether Accessibility permission has been granted.
  Future<bool> checkPermission() async {
    debugPrint('[TextSelectionClient] checkPermission: sending');
    final result = await sendForMap('checkPermission');
    final granted = result?['granted'] as bool? ?? false;
    final execPath = result?['execPath'] as String? ?? 'unknown';
    debugPrint('[TextSelectionClient] checkPermission: granted=$granted execPath=$execPath');
    return granted;
  }

  /// Prompt the user to grant Accessibility permission (opens System Settings).
  Future<void> requestPermission() async {
    debugPrint('[TextSelectionClient] requestPermission: sending');
    await send<void>('requestPermission');
    debugPrint('[TextSelectionClient] requestPermission: done');
  }

  /// One-shot query of the current text selection.
  ///
  /// Returns null if nothing is selected or the focused element
  /// doesn't support text selection.
  Future<SelectedText?> getSelection() async {
    final result = await sendForMap('getSelection');
    if (result == null) return null;
    return SelectedText.fromMap(result);
  }

  /// Start monitoring text selection changes system-wide.
  Future<void> startMonitoring() async {
    await send<void>('startMonitoring');
  }

  /// Stop monitoring text selection changes.
  Future<void> stopMonitoring() async {
    await send<void>('stopMonitoring');
  }

  /// Replace the current text selection in the focused element with [text].
  ///
  /// Throws a [PlatformException] if there is no focused element or the
  /// element does not support text replacement via the Accessibility API.
  Future<void> replaceSelection(String text) async {
    await send<void>('replaceSelection', params: {'text': text});
  }

  // ════════════════════════════════════════════════════════════════════════
  // Events
  // ════════════════════════════════════════════════════════════════════════

  /// Called when text is selected (or selection changes) in any app.
  void onSelectionChanged(void Function(SelectedText selection) callback) {
    onEvent('selectionChanged', (event) {
      callback(SelectedText.fromMap(event.data));
    });
  }

  /// Called when the text selection is cleared.
  void onSelectionCleared(void Function() callback) {
    onEvent('selectionCleared', (event) {
      callback();
    });
  }
}
