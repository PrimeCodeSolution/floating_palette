import 'package:flutter/foundation.dart';

/// Utility-window behavior applied on top of a Flutter-owned window.
///
/// These change native window properties after Flutter creates the window.
/// Defaults keep Flutter's own behavior. Removing the [PaletteSurface]
/// restores every property it changed.
///
/// macOS only. Experimental: relies on Flutter windowing internals.
@immutable
class WindowBehavior {
  const WindowBehavior({
    this.visibleWhenInactive = false,
    this.allSpaces = false,
    this.borderless = false,
    this.detachFromParent = false,
  });

  /// Keep the window visible when the user switches to another application.
  /// Flutter satellites hide on deactivation by default.
  final bool visibleWhenInactive;

  /// Show the window on every Space and over full-screen applications.
  final bool allSpaces;

  /// Remove the title bar and window frame.
  final bool borderless;

  /// Stop following the parent window. Applied after the first frame, once
  /// Flutter has positioned the window. The window no longer moves with,
  /// or hides with, its parent.
  final bool detachFromParent;

  /// Behavior for an independent, always-available utility palette.
  static const utility = WindowBehavior(
    visibleWhenInactive: true,
    allSpaces: true,
    borderless: true,
    detachFromParent: true,
  );

  Map<String, Object> toMap() => {
    'visibleWhenInactive': visibleWhenInactive,
    'allSpaces': allSpaces,
    'borderless': borderless,
    'detachFromParent': detachFromParent,
  };

  @override
  bool operator ==(Object other) =>
      other is WindowBehavior &&
      visibleWhenInactive == other.visibleWhenInactive &&
      allSpaces == other.allSpaces &&
      borderless == other.borderless &&
      detachFromParent == other.detachFromParent;

  @override
  int get hashCode =>
      Object.hash(visibleWhenInactive, allSpaces, borderless, detachFromParent);
}
