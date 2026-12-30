import 'package:flutter/material.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Carries [child] from one page to the next, so an item tapped on the first
/// appears to travel to its place on the second.
///
/// Give the same [tag] to the item on both pages. The two may differ in size
/// and design: each keeps its own proportions as it travels and one gives way
/// to the other.
///
/// ```dart
/// GtSharedElement(
///   tag: ('transaction', transaction.reference),
///   child: GtAvatar(initials: transaction.initials),
/// )
/// ```
///
/// A [tag] must appear only once on a page, or the next navigation throws in
/// debug builds, so include something unique such as a reference. A page also
/// counts the tabs it keeps alive out of sight: an item listed in two of them
/// needs a different tag in each.
///
/// Items travel only between full pages. A bottom sheet or dialog shows its
/// item in place. Nothing travels when the platform asks for reduced motion.
///
/// Suits small, solid items such as avatars, logos and cards. Avoid text, and
/// any [child] holding a [GlobalKey], since it is drawn twice on the way.
class GtSharedElement extends GtStatelessWidget {
  /// Identifies the item on both pages.
  ///
  /// Null leaves [child] as it is, with nothing travelling.
  final Object? tag;

  /// The item to carry across.
  final Widget child;

  /// Creates a [GtSharedElement].
  const GtSharedElement({required this.tag, required this.child, super.key});

  /// Builds the copy that travels above both pages.
  static Widget _buildShuttle(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    return _GtSharedElementShuttle(
      // A pop plays the page's animation backwards.
      progress: switch (direction) {
        .push => animation,
        .pop => ReverseAnimation(animation),
      },
      from: _GtSharedElementSnapshot.of(fromContext),
      to: _GtSharedElementSnapshot.of(toContext),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (tag == null) return child;

    return HeroMode(
      enabled: !context.reduceMotion,
      child: Hero(
        tag: _GtSharedElementTag(tag!),
        transitionOnUserGestures: true,
        flightShuttleBuilder: _buildShuttle,
        child: child,
      ),
    );
  }
}

/// Keeps a [GtSharedElement.tag] from matching a [Hero] elsewhere in the
/// design system or the app that happens to use the same value.
@immutable
class _GtSharedElementTag {
  /// The tag supplied by the caller.
  final Object value;

  /// Creates a [_GtSharedElementTag].
  const _GtSharedElementTag(this.value);

  @override
  bool operator ==(Object other) {
    return other is _GtSharedElementTag && other.value == value;
  }

  @override
  int get hashCode => Object.hash(_GtSharedElementTag, value);

  @override
  String toString() => 'GtSharedElement($value)';
}

/// One end of a [GtSharedElement]'s journey: its content and natural size,
/// with the themes of the page it sits on.
///
/// The copy travels in the navigator's overlay, above any theme scoped to a
/// page, and would otherwise turn to the app-wide brand on the way.
class _GtSharedElementSnapshot extends GtStatelessWidget {
  /// The size the item has on its page.
  final Size size;

  /// The item, wrapped in its page's themes.
  final Widget child;

  /// Creates a [_GtSharedElementSnapshot].
  const _GtSharedElementSnapshot({required this.size, required this.child});

  /// Creates a [_GtSharedElementSnapshot] of the [Hero] at [context].
  factory _GtSharedElementSnapshot.of(BuildContext context) {
    final hero = context.widget as Hero;
    final box = context.findRenderObject() as RenderBox?;
    final themes = context.capturedThemes(useRootNavigator: false);

    return _GtSharedElementSnapshot(
      size: box?.size ?? .zero,
      child: themes.wrap(Material(type: .transparency, child: hero.child)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (size.isEmpty) return const SizedBox.shrink();

    return FittedBox(
      child: SizedBox.fromSize(size: size, child: child),
    );
  }
}

/// The travelling copy of a [GtSharedElement].
///
/// [to] fades in over [from] before [from] leaves, so two solid items never
/// turn see-through halfway.
class _GtSharedElementShuttle extends GtStatelessWidget {
  /// Runs 0 → 1 over the journey.
  final Animation<double> progress;

  /// The item as it was on the page being left.
  final Widget from;

  /// The item as it will be on the page being entered.
  final Widget to;

  /// Creates a [_GtSharedElementShuttle].
  const _GtSharedElementShuttle({
    required this.progress,
    required this.from,
    required this.to,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Stack(
          fit: .expand,
          children: [
            FadeTransition(
              opacity: ReverseAnimation(
                progress.drive(CurveTween(curve: const Interval(.5, 1))),
              ),
              child: from,
            ),
            FadeTransition(
              opacity: progress.drive(CurveTween(curve: const Interval(0, .5))),
              child: to,
            ),
          ],
        ),
      ),
    );
  }
}
