import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A utility class for managing and displaying toast overlays in the GT Mobile Design System.
class GtToast extends GtOverlay {
  /// The overlay entry showing the toast. Null while none is up.
  OverlayEntry? _entry;

  /// Whether [_entry] has been put on the overlay, so a second [show] is
  /// ignored while a toast is up.
  bool _inserted = false;

  /// The least time a toast stays up while a screen reader is in use.
  ///
  /// A toast has no close button, and a screen reader may still be reading
  /// something else when it appears.
  static const accessibleMinimumDuration = Duration(seconds: 10);

  /// Creates a [GtToast] instance associated with the given context.
  GtToast.of(super.context) : super(closableOnNavigation: false);

  /// Displays a toast overlay with the specified [message].
  ///
  /// Automatically dismisses after the given [duration] (in milliseconds).
  /// While a screen reader is in use the toast stays for at least
  /// [accessibleMinimumDuration], so there is time to hear it out.
  /// Can optionally include an [icon] and a visual [type] (defaults to [GtPillVariant.strong]).
  void show(
    String message, {
    IconData? icon,
    int duration = 3000,
    GtPillVariant? type,
  }) {
    Duration timeout = duration.milliseconds;
    final accessible = MediaQuery.maybeAccessibleNavigationOf(context) ?? false;
    if (accessible && timeout < accessibleMinimumDuration) {
      timeout = accessibleMinimumDuration;
    }
    runThrowableTask(() {
      if (_entry != null || _inserted) return;
      super.closeExistingOverlays();

      _entry = buildEntry((context) {
        return GtToastOverlay(message, icon: icon, type: type ?? .strong);
      });
      _inserted = true;
      super.present(entry: _entry!, instance: this);
      Timer(timeout, close);
    }, onError: close);
  }

  /// Manually closes the currently displayed toast overlay, if any.
  @override
  close() {
    tryRunThrowableTask(() {
      if (_entry != null && _inserted) {
        _entry?.remove();
        _entry = null;
        _inserted = false;
      }
    });
  }
}

/// The visual representation of a toast overlay.
///
/// Typically used internally by [GtToast] to render the notification on screen.
class GtToastOverlay extends GtStatelessWidget {
  /// The text message displayed in the toast.
  final String message;

  /// An optional icon displayed next to the message.
  final IconData? icon;

  /// The visual variant of the toast, determining its overall styling.
  final GtPillVariant type;

  /// Creates a [GtToastOverlay].
  const GtToastOverlay(
    this.message, {
    required this.type,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // A live region, so a screen reader speaks the toast as it appears
    // without moving focus to it.
    return GtLiveRegion(
      child: Material(
        type: .transparency,
        color: Colors.transparent,
        child: SafeArea(
          minimum: context.insets.defaultAllInsets,
          child: RepaintBoundary(
            child: TweenAnimationBuilder(
              tween: Tween<FractionalOffset>(
                begin: const FractionalOffset(.5, -0.1),
                end: const FractionalOffset(.5, .02),
              ),
              duration: context.motionDuration(500.milliseconds),
              curve: GtSpringCurves.bouncy,
              builder: (context, offset, child) {
                return GtToastPill(
                  text: message,
                  variant: type,
                  icon: icon,
                  alignment: offset,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
