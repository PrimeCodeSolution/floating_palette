import Cocoa
import FlutterMacOS

// Single-engine multi-view AppDelegate: creates ONE shared engine and registers
// the generated plugins on it. No FlutterViewController is attached at launch
// (multi-view requires enabling multi-view before any view controller exists);
// `runWidget` + the windowing API create the host window and palette views.
// The engine-per-window version is backed up as AppDelegate.swift.perengine.bak.
@main
class AppDelegate: FlutterAppDelegate {
  var engine: FlutterEngine?

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func applicationDidFinishLaunching(_ notification: Notification) {
    assert(!NSApp.windows.contains { $0 is MainFlutterWindow },
           "The multi-view runner must not instantiate a legacy nib window")
    let engine = FlutterEngine(name: "floating_palette_shared", project: nil)
    engine.run(withEntrypoint: nil)
    RegisterGeneratedPlugins(registry: engine)
    self.engine = engine
    super.applicationDidFinishLaunching(notification)
  }
}
