import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// Announces changes within [child] to assistive technologies as they happen.
///
/// Screen readers only speak what the user has navigated to, so a subtree that
/// swaps from a loading spinner to a success message is silent by default.
/// Wrapping it in a live region makes the change spoken without stealing focus.
///
/// Use this for state that changes on its own: transfer results, form
/// validation errors, countdowns, and inline status messages. Do not use it
/// for content the user changes themselves — that is already announced.
class GtLiveRegion extends StatelessWidget {
  /// An accessible name describing the region as a whole.
  final String? label;

  /// Whether announcements are currently active.
  ///
  /// Set this to false while the region is idle so that unrelated rebuilds do
  /// not produce speech.
  final bool enabled;

  /// The subtree whose changes should be announced.
  final Widget child;

  /// Creates a [GtLiveRegion].
  const GtLiveRegion({
    required this.child,
    this.label,
    this.enabled = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: child,
    );
  }
}

/// Imperative screen-reader announcements.
///
/// Prefer [GtLiveRegion] wherever the change is expressed in the widget tree.
/// Android has deprecated its announcement API because TalkBack clears its
/// speech queue to service it, so these helpers interrupt the user in a way a
/// live region does not.
///
/// Reach for them only when the change has no on-screen representation, or when
/// it happens outside of a build — a route dismissal, a background task
/// finishing, a copy-to-clipboard confirmation.
abstract final class GtAnnouncer {
  /// Speaks [message] once the current utterance finishes.
  ///
  /// Use for confirmations and status updates that are not time critical.
  /// Returns without doing anything when the platform has no announcement
  /// support, or when [message] is blank.
  static Future<void> announce(BuildContext context, String message) {
    return _send(context, message, Assertiveness.polite);
  }

  /// Speaks [message] immediately, interrupting any in-progress speech.
  ///
  /// Reserve this for errors and failures the user must not miss. Overusing it
  /// makes the interface feel like it is shouting.
  static Future<void> alert(BuildContext context, String message) {
    return _send(context, message, Assertiveness.assertive);
  }

  /// Sends [message] to the platform with the given [assertiveness].
  ///
  /// Does nothing for a blank message, an unmounted [context], or a platform
  /// without announcement support.
  static Future<void> _send(
    BuildContext context,
    String message,
    Assertiveness assertiveness,
  ) async {
    if (message.trim().isEmpty) return;
    if (!context.mounted) return;
    if (!MediaQuery.supportsAnnounceOf(context)) return;

    await SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.maybeOf(context) ?? TextDirection.ltr,
      assertiveness: assertiveness,
    );
  }
}

/// Speaks [message] once when this widget is first shown, and again whenever
/// [message] changes, without moving focus.
///
/// Use it where something replaces what the user was reading and a live
/// region would not do: the new content is a whole panel with a button in it,
/// such as an error state with a retry, or it appears while focus stays on
/// another control, such as a resend link appearing under a code field.
/// [GtLiveRegion] still suits a single line of text that changes in place.
///
/// Nothing is spoken when no screen reader is running.
class GtAnnouncement extends StatefulWidget {
  /// What to say, already localised. Null or blank says nothing.
  final String? message;

  /// Whether [message] interrupts what is being read, through
  /// [GtAnnouncer.alert], rather than waiting its turn. Reserve it for errors.
  /// Defaults to false.
  final bool assertive;

  /// Whether [message] is spoken when the widget is first shown, rather than
  /// only when it later changes. Defaults to true.
  final bool announceInitial;

  /// The content the message describes.
  final Widget child;

  /// Creates a [GtAnnouncement].
  const GtAnnouncement({
    required this.message,
    required this.child,
    this.assertive = false,
    this.announceInitial = true,
    super.key,
  });

  @override
  State<GtAnnouncement> createState() => _GtAnnouncementState();
}

/// The state for [GtAnnouncement], which sends each announcement after the
/// frame that shows it.
class _GtAnnouncementState extends State<GtAnnouncement> {
  @override
  void initState() {
    super.initState();
    if (widget.announceInitial) _announceAfterFrame();
  }

  @override
  void didUpdateWidget(covariant GtAnnouncement oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message) _announceAfterFrame();
  }

  /// Announces [GtAnnouncement.message] once the frame showing it is drawn,
  /// so the words and the screen agree.
  void _announceAfterFrame() {
    final message = widget.message;
    if (message == null || message.trim().isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.message != message) return;
      if (widget.assertive) {
        GtAnnouncer.alert(context, message);
      } else {
        GtAnnouncer.announce(context, message);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
