# [Desktop windowing] Support persistent utility palettes

## Use case

Desktop utilities need small tool surfaces that remain available while the user works in another application: a reference palette, a scratchpad, a launcher, or actions used alongside an editor. These surfaces are auxiliary, with lifetimes independent of a particular document window.

A typical workflow is:

1. Open a palette, then switch to another application. The palette remains visible.
2. Click an action in the palette without unnecessarily activating its application or bringing document windows forward.
3. Deliberately focus a text field when keyboard input is needed, using the platform's supported activation and text-composition behavior.
4. Dismiss and reopen the palette with its draft preserved. Closing a document window does not destroy an application-owned palette.

This involves separate decisions about visibility, pointer input, keyboard focus, application activation, and ownership. It does not assume every platform supports every combination.

### Motivation and prior work

This request grew out of building [floating_palette][package-release], a macOS package that implemented these palettes with [independent native panels][existing-panel], one Flutter engine per panel. We are migrating it to Flutter-owned, shared-engine windows, and the new package version only decorates windows that Flutter creates. We would like to contribute that experience to defining supported palette behavior within Flutter's windowing model.

![Original floating_palette macOS demo: a clock palette moves independently and stays above the example window][palette-demo]

*Original package recording: the clock palette is dragged independently and remains above the example window as that window moves. The [editor demo][editor-demo] shows the original editor and virtual-keyboard palettes.*

These recordings show the original engine-per-panel implementation. Focus, text composition, and lifetime behavior in an upstream integration still need explicit validation.

### Current behavior

Satellites are the closest existing window type, and they already cover much of this use case. Observations below are from source at Flutter main `7cdce6072827` (2026-12-24).

**macOS** ([#194390][satellite-pr]). A satellite is a `FlutterSatelliteWindow : NSPanel` with `NSWindowStyleMaskNonactivatingPanel`, `floatingPanel = YES` and `becomesKeyOnlyIfNeeded = YES`. It becomes key only when Flutter requests first responder. This already matches steps 2 and 3. The remaining differences are lifetime and visibility: [creation][satellite-native] requires a parent, attaches the panel with `addChildWindow:`, and sets `hidesOnDeactivate = YES`. The panel therefore disappears when the user switches applications (step 1), and its lifetime is tied to the parent (step 4).

**Windows** ([#192939][satellite-win32-pr]). A satellite is an [owned top-level window][satellite-win32] with a caption and system menu. It does not hide on deactivation, but it is "decorated and activatable like a regular window", so step 2 activates the application. Ownership by the parent also ties its lifetime and z-order to that parent.

The platforms differ on which steps are already met: macOS meets the activation steps and misses persistence, while Windows is persistent but activating. That makes a shared contract worth defining before either embedder changes.

Satellite reparenting already lets an inspector move between documents. It does not provide an independent lifetime after the last parent is destroyed. Regular windows are independent, but the common API does not express nonactivating utility behavior. Popups support keyboard input with transient focus and dismissal semantics. [Satellite contract][satellite-contract], [common controller][controller-contract], [popup contract][popup-contract]

### Alternatives considered

- **Use an attached satellite or popup.** Appropriate for document tools and transient interactions. Their ownership and visibility policies differ from a persistent utility.
- **Use a regular window and keep application state in Dart.** Recreating a window can preserve a draft. It does not provide nonactivating behavior or retained native hide/show.
- **Implement a native extension using the window handle.** Flutter exposes the native window on each platform ([macOS handle][native-handle]). Our package already uses it to apply corner radius, blur, shadow, floating level and click-through to Flutter-owned windows, and restores them when detached, without replacing Flutter's window delegate. We expect a plugin can also change properties such as `hidesOnDeactivate` or `collectionBehavior` after creation. What a plugin cannot safely change is the parent/child relationship and window lifetime, because Flutter's controller, positioner and teardown logic rely on them. We have not yet measured how far post-creation changes go, and the answer would narrow this request.

Related work: [desktop multi-window support][multi-window], the [windowing API umbrella issue][windowing-tracker], and the existing [always-on-top request][always-on-top]. This request concerns coordinated visibility, activation and lifetime policies for utilities, not stacking alone.

## Proposal

Support opt-in persistent utility behavior within Flutter's windowing system, building on satellites. Start by agreeing on a contract for:

1. **Ownership and visibility:** an application-owned utility can stay visible when the application deactivates and can outlive the document window that opened it. Continuing after the last document closes remains an explicit application decision.
2. **Activation and input:** showing or updating the palette, and clicking in it, need not activate the application where the OS allows this (already true for macOS satellites). Requesting keyboard focus has defined behavior. Text input must work with Flutter controls, focus traversal and IME. Text entry without activating the application is not a universal requirement.
3. **Hide/show and destruction:** define whether an existing surface can be hidden and shown again, which controller and widget state is retained, and when resources are released. Preserving application data in Dart already works; retaining the surface is the additional behavior to evaluate.

An implementation should keep Flutter's ownership of its windows and views, including first-frame presentation, text input, accessibility, frame scheduling and cleanup. A visible utility should keep updating while another application is active. Existing satellite defaults should not change.

The API shape is open. Possible shapes, from smallest to largest:

- **Satellite options:** for example, opting out of hide-on-deactivate, plus a nonactivating option on Windows.
- **A satellite that is not tied to one parent:** it is owned by the application, or its parent may become null, so it can outlive document windows.
- **A separate utility window type**, if neither of the above fits the satellite contract.

Before adding public API, we would show which requirements a native-handle extension cannot reliably satisfy. A macOS proof would establish the motivating behavior. Windows and Linux need an explicit assessment of supported semantics before claiming a common desktop contract. Requests should respect OS and compositor policy and document unsupported behavior.

Reuse Flutter's existing content sizing and shared Dart state. Workspace and full-screen policies (for example, showing over full-screen applications or on all macOS Spaces), desktop-relative placement and general stacking controls can be separate follow-ups. Native materials, capture, global shortcuts, selection monitoring, click-through regions, snapping groups and window effects are outside this request.

To validate a solution, exercise app switching, pointer interaction, text entry and composition, updates while inactive, repeated hide/show, parent destruction, and native close while focused. These are proposed checks, not claims that a solution has passed them.

**Feedback requested:** Does this behavior belong in satellites, or in the native extension layer? If an upstream change is needed, what is the smallest ownership and visibility contract, or hook, that maintainers would support?

[satellite-pr]: https://github.com/flutter/flutter/pull/194390
[satellite-win32-pr]: https://github.com/flutter/flutter/pull/192939
[satellite-native]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L585-L650
[satellite-win32]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/engine/src/flutter/shell/platform/windows/host_window_satellite.cc#L17-L58
[satellite-contract]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/packages/flutter/lib/src/widgets/_window.dart#L1106-L1153
[controller-contract]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/packages/flutter/lib/src/widgets/_window.dart#L66-L106
[popup-contract]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/packages/flutter/lib/src/widgets/_window.dart#L899-L926
[native-handle]: https://github.com/flutter/flutter/blob/7cdce6072827c4f15dc1eb0e4477b6e7d80e21ce/packages/flutter/lib/src/widgets/_window_macos.dart#L213-L222
[package-release]: https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/README.md
[palette-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-clock.webp
[editor-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-notion.webp
[existing-panel]: https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L269
[multi-window]: https://github.com/flutter/flutter/issues/30701
[windowing-tracker]: https://github.com/flutter/flutter/issues/142631
[always-on-top]: https://github.com/flutter/flutter/issues/79840
