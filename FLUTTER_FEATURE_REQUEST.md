# [Desktop] Allow registering custom native windows (e.g., NSPanel) as secondary FlutterViews in Multi-View architecture

## Use case

Developers building advanced desktop utilities (such as Spotlight-style launchers, Notion-style floating slash menus, or omnipresent AI chat bubbles) heavily rely on highly customized native window subclasses. 

For example, on macOS, utility palettes must use `NSPanel` (instead of standard `NSWindow`) to configure properties like `.canJoinAllSpaces` (allowing the panel to hover above other full-screen apps or Spaces). Furthermore, these custom panels often need to override `becomeKey` and `resignKey` to maintain a visually "active" state (like vibrant Liquid Glass) without stealing focus from the user's primary application. Similar Win32 subclassing is required on Windows for hit-testing and transparency regions.

## Problem

Historically, to achieve these custom window behaviors, the community has relied on plugins that spawn entirely separate `FlutterEngine` instances for each window (the "engine-per-window" model). This is highly resource-intensive (consuming ~30MB of RAM per window) and introduces startup latency.

With the exciting upcoming Single-Engine Multi-View APIs (e.g., `PlatformDispatcher.views`), we will finally be able to spawn secondary windows from the same engine and share state across a single Dart isolate. 

However, if the desktop embedder abstracts the window creation process entirely—forcing all secondary views to be standard `NSWindow` or dialog sheets—developers will be blocked from migrating. We will lose the ability to apply the critical low-level window customizations required for specialized desktop utilities.

## Proposal

We propose exposing an embedder-level API on macOS, Windows, and Linux that allows developers to instantiate a custom native window subclass on the platform side, and explicitly register it as a secondary `FlutterView` managed by the main `FlutterEngine`.

### Proposed API Shape (Example for macOS)

Instead of the engine creating the window internally, the host application can supply the window to the engine:

```swift
// 1. Host creates a highly customized native window
let customUtilityPanel = KeyablePanel(
    contentRect: NSRect(x: 0, y: 0, width: 300, height: 400),
    styleMask: [.borderless, .nonactivatingPanel],
    backing: .buffered,
    defer: false
)
customUtilityPanel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

// 2. Register this custom panel to the existing engine as a new view
// (This is the proposed API addition to the macOS embedder)
let secondaryViewId = flutterEngine.registerSecondaryView(forWindow: customUtilityPanel)
```

By allowing the host platform code to handle the window instantiation and pass it to the engine, the Flutter framework can achieve the massive performance gains of the Single-Engine Multi-View architecture, while still empowering developers to build elite, native-feeling desktop utility tools.
