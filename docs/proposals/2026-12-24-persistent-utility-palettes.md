# [Desktop windowing] Support persistent utility windows

## Use case

Many desktop apps need small floating windows that stay available while the user works in another application: music or video mini-players, timers, sticky notes, screen-recording controls, accessibility tools (on-screen keyboards, magnifiers), floating call/chat bubbles, launchers, and inspectors.

The common workflow is:

1. Open the utility window and switch to another app. The utility stays visible.
2. Click controls in it without activating its app or raising document windows.
3. Focus a text field when keyboard input (including IME) is needed.
4. Close all document windows—or hide and reopen the utility—without destroying the utility window or losing its state.

This request comes from migrating [floating_palette][package-release] (previously engine-per-panel on macOS) to Flutter's single-engine windowing API.

![Original floating_palette macOS demo: a clock palette moves independently and stays above the example window][palette-demo]

*[TODO before submitting: add a short recording on current Flutter `master` using `multiple_windows` showing a satellite disappearing on app switch.]*

### Current behavior

Checked on Flutter `master` `bc1f407ef4` (engine `7cdce60728`, 2026-12-24):

- **macOS** ([#194390][satellite-pr]): `SatelliteWindowController` creates a floating, nonactivating `FlutterSatelliteWindow : NSPanel` that only becomes key when Flutter requests first responder. That already covers steps 2 and 3. However, [creation][satellite-native] requires a non-null parent, attaches via `addChildWindow:`, and sets `hidesOnDeactivate = YES`, which breaks steps 1 and 4.
- **Windows** ([#192939][satellite-win32-pr]): [HostWindowSatellite][satellite-win32] stays visible on deactivation (step 1), but is parent-owned and activatable like a regular window (breaking steps 2 and 4).

### What a plugin can—and cannot—do today

We tested overriding a macOS satellite through [`windowHandle`][native-handle] on `bc1f407ef4`. Several properties already work cleanly from a plugin:
- `hidesOnDeactivate = false` keeps the satellite visible when switching to another app.
- `collectionBehavior` (`.canJoinAllSpaces`, `.fullScreenAuxiliary`) and borderless `styleMask` work with shrink-wrap sizing (though mutating `styleMask` resets `level`, requiring `.floating` to be re-applied).
- `orderOut` / `orderFrontRegardless` hide and restore the window without destroying the Flutter view.

What a plugin **cannot** cleanly solve without fighting Flutter's internals:

1. **Mandatory parent window:** `SatelliteWindowController` requires a parent and ties child lifetime to it. Keeping a palette alive after document windows close requires creating a permanent invisible `1×1` `alpha=0` anchor window (calling `orderOut` on the anchor prevents child satellites from appearing).
2. **No screen-relative positioning:** `WindowPositioner` positions satellites relative to their parent's frame. Anchoring to a `1×1` window collapses/clips offsets.
3. **No first-frame hook:** detaching the satellite (`removeChildWindow:`) must wait until Flutter's internal `onFirstFrame` finishes positioning, forcing plugins to poll `window.alphaValue > 0`.
4. **App termination:** keeping an invisible `alpha=0` anchor prevents `applicationShouldTerminateAfterLastWindowClosed` from firing when all visible windows close.
5. **Cross-platform activation:** Windows satellites still activate the app on click.

Related issues: [multi-window support][multi-window], [windowing API tracker][windowing-tracker], and [always-on-top][always-on-top].

## Proposal

Add opt-in support for application-owned, persistent utility windows on top of Flutter's windowing system, preserving existing satellite defaults and Flutter's ownership of views, input, IME, accessibility, and teardown.

Possible API shapes, from smallest to largest:

1. **Extend `SatelliteWindowController`:** allow `parent: null` (application-owned, with screen-relative positioning) plus opt-in persistence (`hidesOnDeactivate: false` on macOS) and nonactivating behavior on Windows.
2. **Retained hide/show:** expose `hide()` / `show()` on `BaseWindowController` so apps don't call native `orderOut`/`orderFront` out of band with Flutter's controller state.
3. **A dedicated utility window controller**, if parentless lifetime doesn't fit the satellite contract.

Visual effects (blur, corner radius, shadows), global hotkeys, click-through regions, and custom shapes are explicitly out of scope and belong in plugins.

**Question for maintainers:** Does parentless, persistent utility behavior belong in `SatelliteWindowController`, or as a separate window archetype?

[satellite-pr]: https://github.com/flutter/flutter/pull/194390
[satellite-win32-pr]: https://github.com/flutter/flutter/pull/192939
[satellite-native]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L585-L650
[satellite-win32]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/engine/src/flutter/shell/platform/windows/host_window_satellite.cc#L17-L58
[native-handle]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/packages/flutter/lib/src/widgets/_window_macos.dart#L213-L222
[package-release]: https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/README.md
[palette-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-clock.webp
[multi-window]: https://github.com/flutter/flutter/issues/30701
[windowing-tracker]: https://github.com/flutter/flutter/issues/142631
[always-on-top]: https://github.com/flutter/flutter/issues/79840
