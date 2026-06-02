import Cocoa
import FlutterMacOS

// Single-engine multi-view runner: this window is intentionally empty. In
// multi-view mode the shared engine (created in AppDelegate) drives all views;
// `runWidget` + the windowing API create the host window and palette views.
// The engine-per-window version is backed up as
// MainFlutterWindow.swift.perengine.bak.
class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    super.awakeFromNib()
  }
}
