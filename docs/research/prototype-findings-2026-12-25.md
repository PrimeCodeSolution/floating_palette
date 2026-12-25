# macOS single-engine utility palette prototype findings (2026-12-25)

Tested on macOS (arm64) with Flutter `master` `bc1f407ef4` (Engine `7cdce60728`, `3.52.0-1.0.pre-436`, `--enable-windowing`).

## What worked via native-handle overrides

Using `BaseWindowControllerMacOS.windowHandle` on top of Flutter's `SatelliteWindowController.shrinkWrap`:

1. **Stay visible when app is inactive:** `window.hidesOnDeactivate = false` kept both palettes on screen (`alpha=1`, `layer=3`) after activating Finder.
2. **All Spaces & over full-screen apps:** removing `.moveToActiveSpace` and inserting `[.canJoinAllSpaces, .fullScreenAuxiliary]` into `collectionBehavior` applied cleanly.
3. **Borderless + shrink-wrap sizing:** stripping frame bits from `styleMask` (keeping `.nonactivatingPanel` and `.resizable`) rendered both palettes borderless at exact content size (`330×239`, no title-bar height).
4. **Hide / show without destroying:** `window.orderOut(nil)` and `window.orderFrontRegardless()` hid `Palette 1` with `controller.isDestroyed == false` and restored it on `layer=3` with its Flutter view and widget state intact.
5. **Surviving document-window close:** parenting satellites to an invisible 1×1 anchor `WindowController` and detaching them via `parent.removeChildWindow(window)` + `orderFrontRegardless()` after first frame kept both palettes alive and on screen (`layer=3`) after destroying the host document window.

## Friction & gaps that a plugin cannot cleanly solve (for the upstream proposal)

1. **Mandatory parent forces an invisible anchor window:** `SatelliteWindowController` asserts `parent != nil` and attaches via `[parent addChildWindow:window ordered:NSWindowAbove]`. Ordering out the anchor window (`orderOut(nil)`) prevented child satellites from appearing on screen, forcing the anchor to remain on screen at `alpha=0` (`1×1`, borderless, `ignoresMouseEvents = true`, `isExcludedFromWindowsMenu = true`).
2. **No screen-relative positioning without a visible parent:** `WindowPositioner` positions satellites relative to their parent's frame. Anchoring to a 1×1 window at `(100, 781)` caused `Palette 1` (`offset: -220, 0`) and `Palette 2` (`offset: +220, 0`) to overlap near `X=-64` (partially off-screen).
3. **First-frame timing race:** Flutter keeps new windows at `alphaValue = 0` until its internal `onFirstFrame` runs `resetPositioner` and sets `alphaValue = 1`. Because `onFirstFrame` is not exposed, the plugin had to poll `window.alphaValue > 0` on a 16ms timer before detaching the child window.
4. **`styleMask` mutation resets window level:** stripping `.utilityWindow` / `.titled` from `FlutterSatelliteWindow` reset its level from `.floating` (`layer=3`) back to `.normal` (`layer=0`), requiring `window.level = .floating` to be re-applied after `styleMask` changes.
5. **App termination lifecycle:** keeping an invisible `alpha=0` anchor window alive prevents `applicationShouldTerminateAfterLastWindowClosed` from firing automatically even after all visible windows and palettes are closed; the app must track visible windows and terminate manually.

## Still to verify manually in interactive use

- Typing and IME composition inside a detached, borderless `TextField` while another app was previously active.
- Dragging a borderless palette by its background (`isMovableByWindowBackground = true`) without fighting Flutter pointer events.
- Showing over a native macOS full-screen app (Space switch).
