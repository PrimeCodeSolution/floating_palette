import 'package:flutter/foundation.dart';

/// Optional native decoration for a Flutter-owned desktop window.
///
/// This does not change Flutter's parent relationship, focus policy, sizing,
/// visibility or window ownership. Currently implemented on macOS.
@immutable
class WindowEffects {
  const WindowEffects({
    this.cornerRadius = 12,
    this.blur = false,
    this.shadow = true,
    this.alwaysOnTop = false,
    this.clickThrough = false,
  }) : assert(cornerRadius >= 0 && cornerRadius < double.infinity);

  final double cornerRadius;
  final bool blur;
  final bool shadow;
  final bool alwaysOnTop;
  final bool clickThrough;

  Map<String, Object> toMap() => {
    'cornerRadius': cornerRadius,
    'blur': blur,
    'shadow': shadow,
    'alwaysOnTop': alwaysOnTop,
    'clickThrough': clickThrough,
  };

  @override
  bool operator ==(Object other) =>
      other is WindowEffects &&
      cornerRadius == other.cornerRadius &&
      blur == other.blur &&
      shadow == other.shadow &&
      alwaysOnTop == other.alwaysOnTop &&
      clickThrough == other.clickThrough;

  @override
  int get hashCode =>
      Object.hash(cornerRadius, blur, shadow, alwaysOnTop, clickThrough);
}
