# Flutter-Owned Palettes Implementation Plan

> Execute inline using the existing feature branch. The user approved the Flutter-first direction in conversation.

## Design

Flutter owns controllers, views, registry, native windows, focus, sizing and destruction. Applications import Flutter windowing types directly; the public package adds only PaletteSurface, a widget that derives its controller from WindowScope and applies optional native decoration. WindowEffects is immutable configuration: rounded corners, blur, shadow, always-on-top and click-through. No palette IDs, generated entry points, serialized messaging, alternate renderer, or parallel lifecycle are needed. Use Dart callbacks and shared state.

The macOS effects attachment borrows a Flutter-owned NSWindow identified by its native handle and view ID, preserves its delegate, snapshots affected properties, restores them on widget detach, and drops its resources when the native window closes. It never creates/destroys a window or view. Other platforms reject native effects explicitly until implemented. Independent cross-app utility windows remain a separate unsupported requirement; attached satellites preserve Flutter's parent relationship and activation behavior.

Existing isolate-oriented interfaces move to explicit legacy imports rather than being mixed into the default interface. The default native registration initializes only the effects path; old native services initialize lazily for legacy commands. Remove the custom shared-view prototype backend and native creation hooks. Keep unrelated pre-existing working-tree edits.

## Steps

1. Test and implement ordered, per-surface effect attachment/update/detach with mocked platform calls. Verify rapid disposal cannot leak a late attachment, failures propagate, and one surface cannot detach another.
2. Add PaletteSurface using Flutter WindowScope and an immutable effects config. Wire a macOS effects service on its own channel with non-owning window lookup, notification cleanup and property restoration.
3. Replace the public entry points; preserve old code under legacy imports and update old example imports. Remove the fork/custom view adapter and runner engine injection.
4. Migrate the default demo to Flutter WindowManager/WindowRegistry and SatelliteWindowController.shrinkWrap. Use a shared notifier and ordinary callbacks, dynamic content sizing, native effects, and native/declarative close/reopen.
5. Analyze new modules, run tests and code generation, build/run the macOS app and inspect native ownership, resizing, effects and lifecycle. Document exact limitations (including upstream hot-restart issues) and run instructions.
