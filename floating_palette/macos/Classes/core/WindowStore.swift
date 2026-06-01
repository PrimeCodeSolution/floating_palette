import Cocoa
import FlutterMacOS
import os.log

/// Stores and tracks all palette windows.
/// Single source of truth for window handles.
final class WindowStore {
    static let shared = WindowStore()

    private var windows: [String: PaletteWindow] = [:]
    private let lock = NSLock()

    private init() {}

    // MARK: - Access

    func get(_ id: String) -> PaletteWindow? {
        lock.lock()
        defer { lock.unlock() }
        return windows[id]
    }

    func exists(_ id: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return windows[id] != nil
    }

    func all() -> [String: PaletteWindow] {
        lock.lock()
        defer { lock.unlock() }
        return windows
    }

    // MARK: - Mutation

    func store(_ id: String, window: PaletteWindow) {
        lock.lock()
        defer { lock.unlock() }
        windows[id] = window
    }

    @discardableResult
    func remove(_ id: String) -> PaletteWindow? {
        lock.lock()
        defer { lock.unlock() }
        return windows.removeValue(forKey: id)
    }

    func clear() {
        lock.lock()
        defer { lock.unlock() }
        windows.removeAll()
    }
}

/// How a palette window is backed by Flutter.
///
/// - `perEngine`: the legacy engine-per-window model — this window owns its own
///   `FlutterEngine` + `FlutterViewController` (a separate Dart isolate).
/// - `sharedEngine`: the single-engine multi-view model — the window is a
///   `FlutterView` (identified by `viewId`) of the app's shared engine. There is
///   no per-window engine; the `NSPanel` was created by the engine's windowing
///   layer and registered here so the stateless services can drive it.
enum PaletteWindowMode {
    case perEngine(engine: FlutterEngine, flutterViewController: FlutterViewController)
    case sharedEngine(viewId: Int)
}

/// Represents a palette window.
///
/// In both modes the window exposes a non-optional `panel` (the `NSPanel`),
/// which is all the stateless services (`Frame`, `Visibility`, `Focus`,
/// `Appearance`, `Snap`, `ZOrder`, …) ever touch. Only the Flutter backing
/// (`engine`/`flutterViewController` vs `viewId`) differs by mode.
final class PaletteWindow {
    let id: String
    let panel: NSPanel

    /// How this window is backed by Flutter (per-engine vs shared-engine).
    let mode: PaletteWindowMode

    /// The per-window engine, or nil in shared-engine mode.
    var engine: FlutterEngine? {
        if case .perEngine(let engine, _) = mode { return engine }
        return nil
    }

    /// The per-window view controller, or nil in shared-engine mode.
    var flutterViewController: FlutterViewController? {
        if case .perEngine(_, let vc) = mode { return vc }
        return nil
    }

    /// The shared-engine FlutterView id, or nil in per-engine mode.
    var viewId: Int? {
        if case .sharedEngine(let viewId) = mode { return viewId }
        return nil
    }

    /// Set once by `WindowService.destroy()` before the window is removed from the store.
    /// Closures that captured this reference can check this flag to bail out early.
    private(set) var isDestroyed: Bool = false

    /// Mark this window as destroyed. Must be called before removing from WindowStore.
    func markDestroyed() { isDestroyed = true }

    /// Method channel for host ↔ palette messaging.
    var messengerChannel: FlutterMethodChannel?

    /// Entry channel for sending commands to palette Flutter engine.
    var entryChannel: FlutterMethodChannel?

    /// Whether the panel is waiting to be revealed after first resize.
    /// Part of "show-after-sized" pattern for flicker-free display.
    var isPendingReveal: Bool = false

    /// Whether to take keyboard focus when revealed.
    /// Set by show command based on focusPolicy.
    var shouldFocus: Bool = true

    /// Size configuration for this palette.
    var sizeConfig: [String: Any] = [:]

    /// Keep the palette engine rendering when unfocused.
    var keepAlive: Bool = false

    /// Whether the palette can be dragged by the user.
    var draggable: Bool = true

    var isVisible: Bool { panel.isVisible }
    var frame: NSRect { panel.frame }

    init(id: String, panel: NSPanel, mode: PaletteWindowMode) {
        self.id = id
        self.panel = panel
        self.mode = mode
    }

    /// Start native window drag using current event.
    /// Returns true if drag was initiated, false if no current event available.
    @discardableResult
    func startDrag() -> Bool {
        guard let event = NSApp.currentEvent else {
            return false
        }

        panel.performDrag(with: event)
        return true
    }

    /// Reveal the panel after Flutter has rendered content.
    /// Called by FFI after first resize or by safety timer.
    func reveal(eventSink: ((String, String, String?, [String: Any]) -> Void)?) {
        guard isPendingReveal else { return }
        isPendingReveal = false

        if shouldFocus {
            // Keep .nonactivatingPanel — toggling it at runtime doesn't update the
            // window server tag (kCGSPreventsActivationTagBit). The panel still
            // receives keyboard input via canBecomeKey + makeKeyAndOrderFront.
            os_log("reveal: makeKeyAndOrderFront (no app activate) id=%{public}@", log: Log.focus, type: .info, id)
            panel.makeKeyAndOrderFront(nil)

            // Make the Flutter view first responder for keyboard input
            if let contentView = panel.contentView {
                panel.makeFirstResponder(contentView)
            }
        } else {
            // Remember current key window before showing
            let previousKeyWindow = NSApp.keyWindow

            // Show without stealing focus - keep nonactivatingPanel style
            panel.orderFront(nil)

            // Restore focus to previous key window if it lost focus
            if let prev = previousKeyWindow, !prev.isKeyWindow {
                prev.makeKey()
            }
        }

        // Notify that panel is now shown
        eventSink?("visibility", "shown", id, [:])
    }
}
