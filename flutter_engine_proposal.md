# Proposal: Allow custom native windows via `WindowingOwner` in Single-Engine Multi-View

## The Problem
With the transition to the Single-Engine Multi-View architecture on Desktop, Flutter developers will finally be able to spawn secondary windows that share the same Dart isolate, saving massive amounts of memory compared to the legacy "engine-per-window" approach.

However, developers building advanced desktop utilities (like floating slash menus, Spotlight-like launchers, omnipresent AI chat bubbles) rely heavily on extremely customized native window classes. For example, on macOS, utility palettes often require a custom `NSPanel` instead of `NSWindow` to configure behaviors like `.nonactivatingPanel` (to prevent stealing focus), `.canJoinAllSpaces` (to hover above full-screen apps), and overriding `resignKey` to maintain visually active states.

Currently, the engine provides extension points like `WidgetsBinding.windowingOwner` and `createRegularWindowController`, which are great seams. But on the native embedder side (e.g., `FlutterWindowController.mm` on macOS), the window class is hardcoded based on the archetype (e.g., `NSWindow` for Regular/Dialog/Tooltip, and `FlutterPopupWindow : NSPanel` for Popup). 

Because we cannot supply our own `NSPanel` subclass (or inject custom `styleMask` and `collectionBehavior` flags before creation), we are completely blocked from adopting the Multi-View architecture for utility apps.

## The Proposal
We propose exposing a creation-request field or hook on the `WindowingOwner` / `createRegularWindowController` path that allows an embedder or plugin to supply the native window instance (or a custom class + config) to the engine.

### Proposed Embedder Hook (macOS Example)

Since the precedent already exists for an `NSPanel`-backed window via `FlutterPopupWindow`, we are not asking to invent the concept—just to make the window class injectable.

```objective-c
// In the macOS embedder API for window creation
- (FlutterViewController*)registerSecondaryViewForWindow:(NSWindow*)customWindow;
```

**Usage by the developer:**
```swift
// 1. Host creates a highly customized native window (e.g. KeyablePanel)
let customUtilityPanel = KeyablePanel(
    contentRect: NSRect(x: 0, y: 0, width: 300, height: 400),
    styleMask: [.borderless, .nonactivatingPanel],
    backing: .buffered,
    defer: false
)
customUtilityPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

// 2. Register this custom panel to the engine's Multi-View pipeline
let viewController = flutterEngine.registerSecondaryView(forWindow: customUtilityPanel)
customUtilityPanel.contentViewController = viewController
```

## Why this is critical
This minor API addition creates a crucial link between two major efforts:
1. The core team's push for a highly efficient, isolate-sharing Multi-View architecture.
2. The community's effort to build elite, native-feeling desktop tools (e.g. `floating_palette`) that require low-level OS window manipulation.

By allowing developers to "bring their own window" (or heavily configure the archetype creation) via `WindowingOwner`, Flutter can serve as the ultimate framework for background utilities and floating productivity tools without compromising on memory performance.
