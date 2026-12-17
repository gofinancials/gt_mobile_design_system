import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Expands the touch-responsive area of [child] without changing layout.
///
/// Both iOS and Android ask for a minimum touch target of roughly 44 to 48
/// logical pixels, but several design-system controls are deliberately drawn
/// smaller than that (a checkbox is 20dp, a pill button is 24dp tall). Growing
/// them visually would reshape every screen that uses them, so this widget
/// instead keeps the painted size untouched and widens only the region that
/// responds to touch.
///
/// The child keeps its own size for layout and painting; hits landing in the
/// surrounding slop are forwarded to the child's centre.
///
/// ## Limitation
///
/// Hit testing can only reach this widget for positions its **parent** also
/// considers a hit. Expanding a 20dp checkbox to 44dp therefore has no effect
/// if the checkbox is wrapped in a box that is itself exactly 20dp — the
/// parent rejects the pointer before this widget is consulted. Place
/// [GtTapTarget] where the surrounding layout has room to give, such as inside
/// a padded list row. This is inherent to non-layout-affecting hit slop; the
/// alternative is [MaterialTapTargetSize.padded], which does reflow the
/// surrounding layout.
///
/// Adjacent expanded targets can also overlap, in which case the first one
/// visited during hit testing wins. Keep spacing between small controls at or
/// above [minSize] where taps must stay unambiguous.
///
/// ## Semantics
///
/// Screen readers and accessibility scanners judge a control's size by its
/// semantics bounds, not its hit area. So this widget also reports the
/// expanded region as the bounds of [child]'s semantics, merging them into
/// one node. Wrap a single control, as a [GtTapTarget] around several would
/// read them as one.
///
/// That node sits inside a plain container node with the control's own
/// bounds. A [Table] files each child node under the cell holding its
/// top-left corner, and the expanded node starts above and before a cell
/// smaller than [minSize], so on its own it would be dropped from the tree.
/// The container starts inside the cell. Having no label or actions, it is
/// not a stop for screen readers.
class GtTapTarget extends StatelessWidget {
  /// The platform-recommended minimum interactive dimension.
  static const Size defaultMinSize = Size(44, 44);

  /// The minimum size of the touch-responsive region.
  ///
  /// Defaults to [defaultMinSize]. The child is never made smaller than it
  /// already is; this only ever grows the responsive area.
  final Size minSize;

  /// The control whose touch-responsive area is expanded.
  final Widget child;

  /// Creates a [GtTapTarget] around [child].
  const GtTapTarget({
    required this.child,
    this.minSize = defaultMinSize,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return _GtTapTargetContainer(
      child: _GtTapTargetArea(minSize: minSize, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Size>('minSize', minSize));
  }
}

/// Gives [GtTapTarget] the container node that keeps its expanded node in a
/// [Table].
class _GtTapTargetContainer extends SingleChildRenderObjectWidget {
  /// Creates a [_GtTapTargetContainer] around [child].
  const _GtTapTargetContainer({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderTapTargetContainer();
  }
}

/// A semantics container with the child's own bounds that leaves hit testing
/// to the child.
///
/// A [Semantics] widget would reject touches outside the painted bounds before
/// [GtRenderTapTarget] could accept them.
class _RenderTapTargetContainer extends RenderProxyBox {
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    return child?.hitTest(result, position: position) ?? false;
  }
}

/// Places a [GtRenderTapTarget] around [child], for [GtTapTarget].
class _GtTapTargetArea extends SingleChildRenderObjectWidget {
  /// The minimum size of the touch-responsive region.
  final Size minSize;

  /// Creates a [_GtTapTargetArea] around [child].
  const _GtTapTargetArea({required this.minSize, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return GtRenderTapTarget(minSize: minSize);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant GtRenderTapTarget renderObject,
  ) {
    renderObject.minSize = minSize;
  }
}

/// The render object backing [GtTapTarget].
///
/// This is a proxy box: it reports the child's own size to the layout system
/// and only overrides hit testing.
class GtRenderTapTarget extends RenderProxyBox {
  /// The minimum size of the touch-responsive region, behind [minSize].
  Size _minSize;

  /// Creates a [GtRenderTapTarget].
  GtRenderTapTarget({required Size minSize, RenderBox? child})
    : _minSize = minSize,
      super(child);

  /// The minimum size of the touch-responsive region.
  Size get minSize => _minSize;

  /// Sets the minimum size of the touch-responsive region.
  set minSize(Size value) {
    if (_minSize == value) return;
    _minSize = value;
  }

  /// The region that responds to touch, centred on the painted bounds.
  Rect get hitRect {
    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: math.max(size.width, _minSize.width),
      height: math.max(size.height, _minSize.height),
    );
  }

  @override
  Rect get semanticBounds => hitRect;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    // The child's node merges into this one, whose bounds are the expanded
    // hit area, so the reported size matches what responds to touch.
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // Positions inside the painted bounds take the ordinary path so that the
    // child's own hit-test geometry (custom borders, circular shapes) still
    // decides the outcome.
    if (super.hitTest(result, position: position)) return true;

    final child = this.child;
    if (child == null || !hitRect.contains(position)) return false;

    // The pointer landed in the slop. Forward it to the child's centre, which
    // is guaranteed to be inside whatever shape the child hit-tests against.
    final center = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (BoxHitTestResult result, Offset position) {
        assert(position == center);
        return child.hitTest(result, position: center);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Size>('minSize', minSize));
  }
}
