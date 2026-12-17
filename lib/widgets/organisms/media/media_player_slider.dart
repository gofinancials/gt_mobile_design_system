import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A widget that displays a customizable slider for media playback.
///
/// It visualizes the current playback progress, total duration, and allows
/// the user to seek to a specific position within the media.
class GtMediaPlayerSlider extends GtStatelessWidget {
  /// The current state of the media player (e.g., playing, paused, loading).
  final MediaPlayerState state;

  /// The current playback position.
  final Duration? position;

  /// The total duration of the media.
  final Duration? duration;

  /// Callback triggered when the user seeks to a new position using the slider.
  final OnChanged<Duration> onSeek;

  /// Creates a [GtMediaPlayerSlider].
  const GtMediaPlayerSlider({
    super.key,
    required this.state,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Nothing here is keyed on the playback position: these sit in fixed
        // slots, so a key that moves with the position would tear the slider
        // and its labels down on every tick — taking the fill animation, and
        // any in-flight scrub, with them.
        _Slider(position, duration: duration, state: state, onSeek: onSeek),
        const GtGap.yBase(),
        // The slider reads both times as its value, so they are not read a
        // second time here.
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DurationText(position?.inSeconds ?? 0),
              _DurationText(duration?.inSeconds ?? 0),
            ],
          ),
        ),
      ],
    );
  }
}

/// A private helper widget that renders a formatted duration string.
class _DurationText extends GtStatelessWidget {
  /// The duration value in seconds.
  final num value;

  /// Creates a [_DurationText] instance.
  const _DurationText(this.value);

  @override
  Widget build(BuildContext context) {
    return GtText(value.asDurationString, style: context.textStyles.body2Xs());
  }
}

/// A private helper widget that renders the interactive progress bar.
class _Slider extends GtStatelessWidget {
  /// Callback triggered when the user scrubs the slider.
  final OnChanged<Duration> onSeek;

  /// The current playback position.
  final Duration? position;

  /// The total duration of the media.
  final Duration? duration;

  /// The current state of the media player.
  final MediaPlayerState state;

  /// Creates a [_Slider] instance.
  const _Slider(
    this.position, {
    required this.state,
    required this.onSeek,
    required this.duration,
  });

  /// Seeks to the position under the drag at [details], ignoring a drag that
  /// has left the track.
  void _handleDrag(PositionedGestureDetails details, BuildContext context) {
    HapticFeedback.lightImpact();
    final offset = details.localPosition.dx;
    final width = context.size?.width ?? 0.1;
    final fraction = offset / width;

    if (fraction < 0 || fraction > 1) return;
    onSeek((max * fraction).seconds);
  }

  /// How far a screen reader's swipe up or down seeks.
  static const _step = Duration(seconds: 10);

  /// How a screen reader reads [at], as in "0:12 of 1:30".
  String _valueAt(num at) =>
      GtA11yStrings.playbackPosition(at.asDurationString, max.asDurationString);

  /// The position [by] away from the current one, kept within the media.
  Duration _seekBy(Duration by) {
    final target = (position ?? Duration.zero) + by;
    if (target < Duration.zero) return Duration.zero;
    final end = duration ?? Duration.zero;
    return target > end ? end : target;
  }

  /// The current position in whole seconds.
  num get extent => (position?.inSeconds ?? 0);

  /// The media's length in whole seconds.
  num get max => (duration?.inSeconds ?? 0);

  /// How far through the media playback is, from 0 to 1.
  double get progress {
    if (extent > 0 && max > 0) return (extent / max);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    if (state != MediaPlayerState.loading && state != MediaPlayerState.idle) {
      final increased = _seekBy(_step);
      final decreased = _seekBy(-_step);

      // An adjustable control for screen readers, which swipe up and down to
      // seek; the drag only answers a finger on the bar.
      return Semantics(
        container: true,
        slider: true,
        value: _valueAt(extent),
        increasedValue: _valueAt(increased.inSeconds),
        decreasedValue: _valueAt(decreased.inSeconds),
        onIncrease: () => onSeek(increased),
        onDecrease: () => onSeek(decreased),
        excludeSemantics: true,
        child: GestureDetector(
          dragStartBehavior: DragStartBehavior.down,
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onHorizontalDragDown: (details) => _handleDrag(details, context),
          child: GtAnimatedProgress(
            value: progress,
            isBuffering: state.isBuffering,
          ),
        ),
      );
    }

    return GtProgress();
  }
}
