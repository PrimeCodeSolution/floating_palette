import Cocoa
import FlutterMacOS

/// Borrows Flutter windows for decoration. Never owns windows, controllers,
/// delegates, view registration, focus, geometry or parent relationships.
final class FlutterWindowEffectsService {
    private let channel: FlutterMethodChannel
    private var attachments: [String: WindowDecoration] = [:]

    init(messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(name: "floating_palette/window_effects", binaryMessenger: messenger)
        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { result(nil); return }
            self.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any], let token = args["token"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Effects token required", details: nil))
            return
        }
        if call.method == "detach" {
            attachments.removeValue(forKey: token)?.detach()
            result(nil)
            return
        }
        guard call.method == "apply" else { result(FlutterMethodNotImplemented); return }
        guard let viewId = args["viewId"] as? Int64,
              let handle = args["windowHandle"] as? Int64,
              let radius = args["cornerRadius"] as? Double, radius.isFinite, radius >= 0 else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Valid view, window and radius required", details: nil))
            return
        }
        // Validate a borrowed address against live AppKit windows; never
        // dereference an arbitrary pointer sent across the channel.
        guard let window = NSApp.windows.first(where: {
            Int64(Int(bitPattern: Unmanaged.passUnretained($0).toOpaque())) == handle
        }), let controller = window.contentViewController as? FlutterViewController,
           controller.attached(), controller.viewIdentifier == viewId else {
            result(FlutterError(code: "WINDOW_GONE", message: "Flutter window no longer exists", details: nil))
            return
        }
        if let existing = attachments[token], existing.window !== window {
            result(FlutterError(code: "STALE_ATTACHMENT", message: "Effects token belongs to another window", details: nil))
            return
        }
        if attachments.contains(where: { $0.key != token && $0.value.window === window }) {
            result(FlutterError(code: "ALREADY_ATTACHED", message: "Use one PaletteSurface per window", details: nil))
            return
        }
        let attachment = attachments[token] ?? WindowDecoration(window: window, controller: controller)
        attachments[token] = attachment
        attachment.onClosed = { [weak self] in
            self?.attachments.removeValue(forKey: token)?.detach(restore: false)
        }
        attachment.apply(args)
        result(nil)
    }

    deinit {
        channel.setMethodCallHandler(nil)
        for attachment in attachments.values { attachment.detach() }
    }
}

private final class WindowDecoration {
    weak var window: NSWindow?
    private weak var controller: FlutterViewController?
    private let background: NSColor
    private let viewBackground: NSColor?
    private let opaque: Bool
    private let shadow: Bool
    private let level: NSWindow.Level
    private let clickThrough: Bool
    private let radius: CGFloat
    private let masksToBounds: Bool
    private var blurView: NSVisualEffectView?
    private var closeObserver: NSObjectProtocol?
    var onClosed: (() -> Void)?

    init(window: NSWindow, controller: FlutterViewController) {
        self.window = window
        self.controller = controller
        background = window.backgroundColor
        viewBackground = controller.backgroundColor
        opaque = window.isOpaque
        shadow = window.hasShadow
        level = window.level
        clickThrough = window.ignoresMouseEvents
        radius = window.contentView?.layer?.cornerRadius ?? 0
        masksToBounds = window.contentView?.layer?.masksToBounds ?? false
        closeObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification, object: window, queue: .main
        ) { [weak self] _ in self?.onClosed?() }
    }

    func apply(_ args: [String: Any]) {
        guard let window = window, let view = window.contentView else { return }
        window.isOpaque = false
        window.backgroundColor = .clear
        controller?.backgroundColor = .clear
        window.hasShadow = args["shadow"] as? Bool ?? true
        window.level = (args["alwaysOnTop"] as? Bool ?? false) ? .floating : level
        window.ignoresMouseEvents = args["clickThrough"] as? Bool ?? false
        view.wantsLayer = true
        view.layer?.cornerRadius = args["cornerRadius"] as? CGFloat ?? 12
        view.layer?.masksToBounds = true
        if args["blur"] as? Bool ?? false {
            if blurView == nil {
                let blur = PaletteBlurView(frame: view.bounds)
                blur.autoresizingMask = [.width, .height]
                blur.material = .hudWindow
                blur.blendingMode = .behindWindow
                blur.state = .followsWindowActiveState
                view.addSubview(blur, positioned: .below, relativeTo: nil)
                blurView = blur
            }
        } else {
            blurView?.removeFromSuperview()
            blurView = nil
        }
        window.invalidateShadow()
    }

    func detach(restore: Bool = true) {
        if let observer = closeObserver {
            NotificationCenter.default.removeObserver(observer)
            closeObserver = nil
        }
        blurView?.removeFromSuperview()
        blurView = nil
        if restore, let window = window {
            window.backgroundColor = background
            window.isOpaque = opaque
            window.hasShadow = shadow
            window.level = level
            window.ignoresMouseEvents = clickThrough
            window.contentView?.layer?.cornerRadius = radius
            window.contentView?.layer?.masksToBounds = masksToBounds
            controller?.backgroundColor = viewBackground
            window.invalidateShadow()
        }
    }
}

/// Decoration must never become an input target in front of Flutter's view.
private final class PaletteBlurView: NSVisualEffectView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
