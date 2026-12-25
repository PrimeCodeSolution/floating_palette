/// Optional native effects for Flutter-owned desktop windows.
///
/// Use Flutter's own windowing controllers, widgets and registry. This package
/// adds decoration through PaletteSurface and does not manage window lifetimes.
library;

export 'src/windowing/palette_surface.dart' show PaletteSurface;
export 'src/windowing/window_effects.dart' show WindowEffects;
export 'src/windowing/window_behavior.dart' show WindowBehavior;
export 'src/windowing/palette_windows.dart' show PaletteWindows;
