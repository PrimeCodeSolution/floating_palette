// Flutter windowing is experimental on the pinned main SDK.
// ignore_for_file: implementation_imports, invalid_use_of_internal_member
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_macos.dart';
import 'effects_attachment.dart';
import 'window_behavior.dart';
import 'window_effects.dart';

/// Applies native effects to the enclosing Flutter [Window].
///
/// Place one surface inside a Window, above or around its app/content widget.
/// The window remains owned by its Flutter controller. Removing the surface
/// restores native decoration without closing or resizing the window.
class PaletteSurface extends StatefulWidget {
  const PaletteSurface({
    super.key,
    this.effects = const WindowEffects(),
    this.behavior = const WindowBehavior(),
    required this.child,
  });
  final WindowEffects effects;
  final WindowBehavior behavior;
  final Widget child;

  @override
  State<PaletteSurface> createState() => _PaletteSurfaceState();
}

class _PaletteSurfaceState extends State<PaletteSurface> {
  BaseWindowController? _controller;
  EffectsAttachment? _attachment;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = WindowScope.of(context);
    if (identical(controller, _controller)) return;
    if (controller is! BaseWindowControllerMacOS) {
      throw UnsupportedError(
        'PaletteSurface native effects currently require macOS.',
      );
    }
    _release();
    _controller = controller;
    _attachment = EffectsAttachment(
      viewId: controller.rootView.viewId,
      windowHandle:
          (controller as BaseWindowControllerMacOS).windowHandle.address,
    );
    _apply();
  }

  @override
  void didUpdateWidget(PaletteSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.effects != oldWidget.effects ||
        widget.behavior != oldWidget.behavior) {
      _apply();
    }
  }

  void _apply() {
    final attachment = _attachment!;
    unawaited(
      attachment.update(widget.effects, widget.behavior).catchError((
        Object error,
        StackTrace stack,
      ) {
        if (mounted &&
            identical(attachment, _attachment) &&
            !_controller!.isDestroyed) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'floating_palette',
              context: ErrorDescription('applying native window effects'),
            ),
          );
        }
      }),
    );
  }

  void _release() {
    final attachment = _attachment;
    _attachment = null;
    if (attachment != null) {
      unawaited(
        attachment.dispose().catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'floating_palette',
              context: ErrorDescription('removing native window effects'),
            ),
          );
        }),
      );
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
