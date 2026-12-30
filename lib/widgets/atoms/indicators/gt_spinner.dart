import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/extensions/extensions.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A versatile spinner that either animates indefinitely or acts as a pie chart.
///
/// When [value] is null, this widget displays a continuous spinning animation.
/// When [value] is provided, it smoothly animates to display a pie chart representing
/// the given progress.
///
/// Both honour [GtAccessibilityContextExtension.reduceMotion]. With it set,
/// the spinner holds a still arc and the pie jumps straight to [value]: a loop
/// that never ends is exactly what reduced motion asks to be spared, and it is
/// also what keeps `pumpAndSettle` from ever returning.
///
/// Tests that draw a spinner — or anything that shows one while it waits, such
/// as a [GtButton] that is loading — settle once they turn
/// [MediaQueryData.disableAnimations] on, either through a `MediaQuery`
/// ancestor or through
/// `tester.platformDispatcher.accessibilityFeaturesTestValue`.
class GtSpinner extends GtStatefulWidget {
  /// The progress value of the spinner, ranging from 0.0 to 1.0.
  ///
  /// If null, the widget acts as an indeterminate spinner and animates indefinitely.
  /// If provided, it paints a determinate pie chart based on the value.
  final double? value;

  /// The background color for the pie chart track when [value] is provided.
  ///
  /// Defaults to [color] with 10% opacity if not specified.
  final Color? trackColor;

  /// The primary color used for the spinner or pie chart value.
  ///
  /// Defaults to the strong text color from the current palette.
  final Color? color;

  /// The thickness of the spinning circular progress indicator.
  final double strokeWidth;

  /// The bounding size (width and height) of the spinner.
  final double size;

  /// The position of the spinner on the cartesian plane.
  ///
  /// Defaults to [Alignment.center].
  final Alignment alignment;

  /// A semantic label for the spinner, used by accessibility frameworks.
  final String? semanticsLabel;

  /// The stroke cap of the spinner. Defaults to [StrokeCap.round].
  /// Only applicable for [value] is not null.
  final StrokeCap strokeCap;

  /// The direction of the spinner. False for anti-clockwise, True for clockwise.
  /// Only applicable for [value] is not null.
  final bool clockwise;

  /// Creates a new [GtSpinner].
  const GtSpinner({
    this.value,
    this.trackColor,
    this.color,
    this.strokeWidth = 4.0,
    this.size = 22,
    this.semanticsLabel,
    super.key,
    this.alignment = .center,
    this.strokeCap = StrokeCap.round,
    this.clockwise = true,
  });

  @override
  State<GtSpinner> createState() => _GtSpinnerState();
}

/// The state for [GtSpinner], which draws a spinning arc, or a progress arc
/// when [GtSpinner.value] is set.
class _GtSpinnerState extends State<GtSpinner> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final trackColor = widget.trackColor;
    final color = widget.color ?? palette.text.strong;
    final reduceMotion = context.reduceMotion;

    return Align(
      alignment: widget.alignment,
      child: Semantics(
        label: widget.semanticsLabel,
        // A spinner appearing is a state change the user cannot see. Marking
        // it live means "Loading" is spoken when it enters the tree instead of
        // leaving the screen silently busy. Only when it has something to say.
        liveRegion: widget.semanticsLabel == null ? null : true,
        // A ring with a value is a progress bar, so it reads how far it has
        // got, such as "40%", rather than nothing.
        value: switch (widget.value) {
          final double value => '${(value.clamp(0, 1) * 100).round()}%',
          null => null,
        },
        container: widget.semanticsLabel != null || widget.value != null,
        child: RepaintBoundary(
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Builder(
              builder: (context) {
                if (widget.value == null) {
                  return RepeatingAnimationBuilder(
                    animatable: Tween<double>(begin: 0.0, end: 360),
                    duration: 1.seconds,
                    // Stopped rather than dropped, so the arc stays on screen
                    // and picks the rotation back up if the setting changes.
                    paused: reduceMotion,
                    builder: (context, value, child) {
                      return Transform.rotate(
                        angle: value * math.pi / 180,
                        child: child,
                      );
                    },
                    child: CustomPaint(
                      painter: GtCircularProgressPainter(
                        color: color,
                        strokeWidth: widget.strokeWidth,
                      ),
                    ),
                  );
                }
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: widget.value),
                  duration: GtMotion.adaptiveDuration(context, 1.seconds),
                  builder: (context, value, child) {
                    return CustomPaint(
                      painter: GtDonutPainter(
                        value: value,
                        strokeWidth: widget.strokeWidth,
                        trackColor: trackColor ?? color.setOpacity(0.1),
                        valueColor: color,
                        strokeCap: widget.strokeCap,
                        antiClockWise: !widget.clockwise,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
