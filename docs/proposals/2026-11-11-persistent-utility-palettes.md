# [Desktop windowing] Support persistent utility palettes

## Use case

Desktop utilities need small tool surfaces that remain available while the user works in another application: a reference palette, a scratchpad, or actions used alongside an editor. These surfaces are auxiliary, with lifetimes independent of a particular document window.

A typical workflow is:

1. Open a palette, then switch to another application. The palette remains visible.
2. Click an action in the palette without unnecessarily activating its application or bringing document windows forward.
3. Deliberately focus a text field when keyboard input is needed, using the platform's supported activation and text-composition behavior.
4. Dismiss and reopen the palette with its draft preserved. Closing a document window does not destroy an application-owned palette.

This involves separate decisions about visibility, pointer input, keyboard focus, application activation, and ownership. It does not assume every platform supports every combination.

### Motivation and prior work

This proposal grew out of building [floating_palette][package-release], a macOS package using [independent native panels][existing-panel] for editing and utility workflows. We are migrating toward Flutter-owned, shared-engine windows and would like to contribute that experience to defining supported palette behavior within Flutter's windowing model.

![Original floating_palette macOS demo: a clock palette moves independently and stays above the example window][palette-demo]

*Original package recording: the clock palette is dragged independently and remains above the example window as that window moves. The [editor demo][editor-demo] shows the original editor and virtual-keyboard palettes.*

These recordings illustrate the original macOS implementation that inspired this request. Focus, text composition, and lifetime behavior in an upstream integration still need explicit validation.

### Current behavior

Flutter's experimental windowing design already identifies satellites as toolboxes and helpers. On macOS, its satellites use a floating, nonactivating `NSPanel`. At Flutter main revision `b98afb524077` (2026-11-11), satellites require a parent and set `hidesOnDeactivate = YES`. This fits an attached application toolbox, but not the independent workflow above. [Windowing design][windowing-design], [macOS implementation][satellite-native]

Satellite reparenting already addresses moving an inspector between documents. It does not provide an independent lifetime after the parent is destroyed. Regular windows provide independence, but the common API does not express the combined utility policies above. Popups already support keyboard input, with transient focus/dismissal semantics. [Satellite contract][satellite-contract], [common controller][controller-contract], [popup contract][popup-contract]

### Alternatives considered

- **Use an attached satellite or popup.** Appropriate for document tools or transient interactions; their ownership and visibility policies differ from the requested persistent utility.
- **Use a regular window and retain application state in Dart.** Recreating a window can preserve a draft. It does not itself supply nonactivating utility behavior or retained native hide/show.
- **Implement a native extension.** Flutter exposes native window handles. A plugin may be sufficient for some or all of this request. The remaining question is which policies can be supported through existing hooks while preserving Flutter's focus, view lifetime, and teardown contracts. [Native handle][native-handle]

Related work includes [desktop multi-window support][multi-window], the [windowing API umbrella issue][windowing-tracker], and the existing [always-on-top request][always-on-top]. This request concerns coordinated visibility, activation, and lifetime policies for utilities.

## Proposal

Support opt-in persistent utility behavior within Flutter's existing windowing system. Start by defining a contract for:

1. **Ownership and visibility:** an application-owned utility can remain visible on deactivation and can outlive a document window. Continuing after the last document closes remains an explicit application decision.
2. **Activation and input:** presenting or updating the palette need not activate the application where the OS permits this. Pointer interaction and requesting keyboard focus have defined behavior. Text input must work with Flutter controls, focus traversal, and IME; text entry without application activation is not a universal requirement.
3. **Hide/show and destruction:** define whether an existing surface can be hidden and shown again, which controller/widget state is retained, and when resources are released. Preserving application data in Dart is already possible; retaining the surface is the additional behavior to evaluate.

An implementation should retain Flutter's ownership of its windows and views, including first-frame presentation, text input, accessibility, frame scheduling, and cleanup. A visible utility should continue to update appropriately while another application is active. Existing satellite defaults should be preserved.

The API shape is open: this might extend satellites, introduce a utility role, or require only a small extension hook. Before adding public API, we should demonstrate any requirement that existing native-handle extensions cannot reliably satisfy. A macOS proof would establish the motivating behavior; Windows and Linux need an explicit assessment of supported semantics and limitations before claiming a common desktop contract. Requests should respect OS/compositor policy and document unsupported behavior.

Reuse Flutter's existing content sizing and shared Dart state. Desktop-relative placement, workspace/fullscreen policies, and general stacking controls can be separate follow-ups. Native materials, capture, global shortcuts, selection monitoring, click-through regions, snapping groups, and window effects are outside this initial request.

To validate a proposed solution, exercise app switching, pointer interaction, text entry/composition, updates while inactive, repeated hide/show, parent destruction, and native close while focused. These are proposed checks, not a claim that a solution has passed them.

**Feedback requested:** Is this behavior intended to fit satellites or the native extension layer? If an upstream change is needed, what is the smallest ownership/visibility contract or hook that maintainers would support?

[windowing-design]: https://flutter.dev/blog/desktop-windowing-apis
[satellite-native]: https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L582-L651
[satellite-contract]: https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1146
[controller-contract]: https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106
[popup-contract]: https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L899-L915
[native-handle]: https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231
[package-release]: https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/README.md
[palette-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-clock.webp
[editor-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-notion.webp
[existing-panel]: https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L269
[multi-window]: https://github.com/flutter/flutter/issues/30701
[windowing-tracker]: https://github.com/flutter/flutter/issues/142631
[always-on-top]: https://github.com/flutter/flutter/issues/79840
