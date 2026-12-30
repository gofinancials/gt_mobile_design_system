import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Where a [GtTray] rests.
enum GtTrayState {
  /// Off the bottom of the page.
  dismissed(-1),

  /// Showing only its [GtTray.collapsedExtent].
  collapsed(0),

  /// Fully open.
  expanded(1);

  /// Creates a [GtTrayState].
  const GtTrayState(this.position);

  /// Where the state sits on the tray's own scale, on which the space between
  /// one state and the next is always 1.
  final double position;
}

/// Opens and closes a [GtTray], and reports where it rests.
///
/// Its value changes as soon as the tray heads for a new state, whether that
/// was asked for here or by a drag. Follow [progress] for the movement itself.
class GtTrayController extends ValueNotifier<GtTrayState> {
  /// The notifier behind [progress].
  final ValueNotifier<double> _progress;

  /// Creates a [GtTrayController] for a tray that starts at [initialState].
  GtTrayController({GtTrayState initialState = .collapsed})
    : _progress = ValueNotifier(initialState == .expanded ? 1 : 0),
      super(initialState);

  /// How far open the tray is, from 0 when collapsed or dismissed to 1 when
  /// expanded.
  ValueListenable<double> get progress => _progress;

  /// Opens the tray fully.
  void expand() => value = .expanded;

  /// Closes the tray down to its [GtTray.collapsedExtent], or brings back a
  /// dismissed one.
  void collapse() => value = .collapsed;

  /// Slides the tray off the page.
  ///
  /// This works even when [GtTray.isDismissible] is off, which governs only
  /// what the user can do.
  void dismiss() => value = .dismissed;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }
}

/// A panel attached to the bottom of a page, dragged between a collapsed and
/// an expanded height.
///
/// Place it last in a [Stack] that fills the page. It takes up the whole stack
/// but leaves everything outside the visible panel free to touch, so leave
/// room for [collapsedExtent] at the end of the page's own content.
///
/// ```dart
/// Stack(
///   children: [
///     const MapView(),
///     GtTray(
///       label: 'Nearby branches',
///       collapsedExtent: 140,
///       header: const BranchesHeader(),
///       builder: (scrollController) => ListView(
///         controller: scrollController,
///         children: branches,
///       ),
///     ),
///   ],
/// )
/// ```
///
/// A drag anywhere on the panel moves it. Once expanded, an upward drag scrolls
/// the content instead, and a downward one moves the panel again when the
/// content is back at its top.
///
/// Use [GtBottomSheet] for content opened as a route of its own, and
/// [GtBottomModal] for a task that must block the page.
///
/// With [showScrim] on, an expanded tray behaves as a modal: the page behind is
/// hidden from screen readers, and the back button, Escape and a tap outside
/// all collapse it.
class GtTray extends GtStatefulWidget {
  /// Names the panel for screen readers, already localised, such as
  /// "Recent transactions".
  ///
  /// It is read on the handle, which opens and closes the tray without a drag.
  final String label;

  /// Opens and closes the tray from outside. The tray makes its own when this
  /// is null, and starts collapsed.
  final GtTrayController? controller;

  /// How much of the tray shows when collapsed, in logical pixels.
  ///
  /// The system's bottom inset is added to it.
  final double collapsedExtent;

  /// The height of the tray when expanded, in logical pixels.
  ///
  /// Never more than the space available. Null takes 90% of that space.
  final double? expandedExtent;

  /// Fixed content between the handle and the scrolling content.
  final Widget? header;

  /// Builds the content.
  ///
  /// Give the controller to its scroll view, or the content will scroll
  /// without ever moving the tray.
  final ValueBuilder<ScrollController> builder;

  /// Whether the user can drag a collapsed tray off the page.
  final bool isDismissible;

  /// Whether the page behind darkens as the tray expands and is held back
  /// while it is open.
  final bool showScrim;

  /// Creates a [GtTray].
  const GtTray({
    required this.label,
    required this.collapsedExtent,
    required this.builder,
    this.controller,
    this.expandedExtent,
    this.header,
    this.isDismissible = false,
    this.showScrim = true,
    super.key,
  }) : assert(collapsedExtent > 0),
       assert(expandedExtent == null || expandedExtent >= collapsedExtent);

  @override
  State<GtTray> createState() => _GtTrayState();
}

/// Owns the tray's position and settles it after a drag.
class _GtTrayState extends State<GtTray> with SingleTickerProviderStateMixin {
  /// The release speed, in logical pixels a second, past which a drag counts
  /// as a fling and its direction alone decides where the tray goes.
  static const double _flingVelocity = 700;

  /// Settles the tray after a drag. Critically damped, so that it arrives
  /// without bouncing past the edge of the page.
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 420,
  );

  /// The controller used when [GtTray.controller] is null.
  late final defaultCtrl = GtTrayController();

  /// The controller in use.
  GtTrayController get _controller => widget.controller ?? defaultCtrl;

  /// Where the tray is on the scale of [GtTrayState.position]. The single
  /// source for its height, corners, shadow and scrim.
  late final AnimationController _position;

  /// Scrolls the content, or moves the tray, as a drag calls for.
  late final _GtTrayScrollController _scrollController;

  /// Holds keyboard focus inside the tray while it is a modal.
  final FocusScopeNode _focusScope = FocusScopeNode(debugLabel: 'GtTray');

  /// What had focus before the tray became a modal.
  FocusNode? _previousFocus;

  /// The state the tray is at or heading for.
  late GtTrayState _target;

  /// The height of the tray when collapsed, as last laid out.
  double _collapsedHeight = 1;

  /// The height of the tray when expanded, as last laid out.
  double _expandedHeight = 1;

  @override
  void initState() {
    super.initState();
    _target = _controller.value;
    _position = AnimationController.unbounded(
      vsync: this,
      value: _target.position,
    )..addListener(_reportProgress);
    _scrollController = _GtTrayScrollController(this);
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (widget.controller == null) defaultCtrl.dispose();
    _scrollController.dispose();
    _focusScope.dispose();
    _position.dispose();
    super.dispose();
  }

  /// Whether the tray currently holds back the page behind it.
  bool get _isModal => widget.showScrim && _target == .expanded;

  /// Whether the tray is resting exactly at one of its states.
  bool get isAtRest =>
      !_position.isAnimating && _position.value == _target.position;

  /// Whether the tray is fully open.
  bool get isFullyExpanded => _position.value >= GtTrayState.expanded.position;

  /// The lowest position a drag can reach.
  double get _lowest {
    final lowest = widget.isDismissible
        ? GtTrayState.dismissed
        : GtTrayState.collapsed;
    return lowest.position;
  }

  /// How many logical pixels one unit of [position] covers.
  double _pixelsPerUnit(double position) {
    if (position < 0) return _collapsedHeight;
    return math.max(1, _expandedHeight - _collapsedHeight);
  }

  /// How much of the tray shows at [position].
  double _heightAt(double position) {
    final height = position < 0
        ? _collapsedHeight * (1 + position)
        : lerpDouble(_collapsedHeight, _expandedHeight, position)!;
    return height.clamp(0, _expandedHeight).toDouble();
  }

  /// Passes the tray's position on to the controller.
  void _reportProgress() {
    _controller._progress.value = _position.value.clamp(0, 1).toDouble();
  }

  /// Follows a state set on the controller rather than reached by a drag.
  void _onControllerChanged() {
    final state = _controller.value;
    if (state == _target) return;
    _setTarget(state);
    if (context.reduceMotion) {
      _position.value = state.position;
      return;
    }
    _position.animateTo(
      state.position,
      duration: GtMotion.fluid,
      curve: Curves.easeOutCubic,
    );
  }

  /// Records [state] as the tray's destination, on the controller too, and
  /// moves focus in or out as the tray starts or stops being a modal.
  void _setTarget(GtTrayState state) {
    if (state == _target) return;
    final wasModal = _isModal;
    setState(() => _target = state);
    _controller.value = state;
    if (wasModal == _isModal) return;
    if (_isModal) return _takeFocus();
    _returnFocus();
  }

  /// Moves focus into the tray, dropping the keyboard if it was up.
  void _takeFocus() {
    if (_focusScope.hasFocus) return;
    _previousFocus = FocusManager.instance.primaryFocus;
    _focusScope.requestFocus();
  }

  /// Returns focus to where it was before the tray opened.
  ///
  /// A text field is left alone, as with every modal in the design system, so
  /// the keyboard does not rise again on its own.
  void _returnFocus() {
    final previous = _previousFocus;
    _previousFocus = null;
    if (!_focusScope.hasFocus) return;
    _focusScope.unfocus();

    final focusContext = previous?.context;
    if (focusContext == null || !focusContext.mounted) return;
    final isTextField =
        focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
    if (!isTextField) previous!.requestFocus();
  }

  /// Stops the tray where it is, for a finger that has just caught it.
  void grab() => _position.stop();

  /// Moves the tray up by [pixels], or down when negative, and returns those
  /// left over once it reaches its limit.
  double dragBy(double pixels) {
    double position = _position.value.clamp(-1, 1).toDouble();
    double remaining = pixels;

    // The two halves of the scale cover different distances, so a drag that
    // crosses the collapsed height is taken in two parts.
    while (remaining != 0) {
      final isRising = remaining > 0;
      final isBelow = isRising ? position < 0 : position <= 0;
      final double limit = switch ((isBelow, isRising)) {
        (true, true) => 0,
        (true, false) => _lowest,
        (false, true) => 1,
        (false, false) => 0,
      };
      final scale = _pixelsPerUnit(isBelow ? -1 : 1);
      final room = (limit - position) * scale;
      if (remaining.abs() <= room.abs()) {
        position += remaining / scale;
        remaining = 0;
        break;
      }
      position = limit;
      remaining -= room;
      if (limit != 0 || (!isRising && _lowest == 0)) break;
    }

    _position.value = position;
    return remaining;
  }

  /// Sends the tray to the state a release at [velocity] calls for, in logical
  /// pixels a second and positive when moving up.
  void settle(double velocity) {
    if (isAtRest) return;
    final state = _destination(velocity);
    _setTarget(state);

    if (context.reduceMotion) {
      _position.value = state.position;
      return;
    }
    _position.animateWith(
      SpringSimulation(
        _spring,
        _position.value,
        state.position,
        velocity / _pixelsPerUnit(_position.value),
        snapToEnd: true,
      ),
    );
  }

  /// The state a release at [velocity] leads to: the next one along for a
  /// fling, and otherwise the nearest.
  GtTrayState _destination(double velocity) {
    final position = _position.value;
    final states = GtTrayState.values.where(
      (state) => state.position >= _lowest,
    );

    if (velocity >= _flingVelocity) {
      return states.firstWhere(
        (state) => state.position >= position,
        orElse: () => states.last,
      );
    }
    if (velocity <= -_flingVelocity) {
      return states.lastWhere(
        (state) => state.position <= position,
        orElse: () => states.first,
      );
    }
    return states.reduce((nearest, state) {
      final isNearer =
          (state.position - position).abs() <
          (nearest.position - position).abs();
      return isNearer ? state : nearest;
    });
  }

  /// Opens a collapsed tray, or collapses an open one.
  void _toggle() {
    if (_target == .expanded) return _controller.collapse();
    _controller.expand();
  }

  /// Collapses the tray in place of leaving the page.
  void _onPopRequest(bool didPop, Object? _) {
    if (didPop || !_isModal) return;
    _controller.collapse();
  }

  /// Takes the tray's two heights from the space it has.
  void _measure(BuildContext context, BoxConstraints constraints) {
    final available = constraints.maxHeight;
    final inset = MediaQuery.paddingOf(context).bottom;
    _collapsedHeight = math.min(widget.collapsedExtent + inset, available);
    _expandedHeight = math.max(
      _collapsedHeight,
      math.min(widget.expandedExtent ?? available * .9, available),
    );
  }

  @override
  Widget build(BuildContext context) {
    final panel = _GtTrayPanel(
      label: widget.label,
      isExpanded: _target == .expanded,
      header: widget.header,
      onToggle: _toggle,
      onDismiss: widget.isDismissible ? _controller.dismiss : null,
      onGrab: grab,
      onDrag: dragBy,
      onRelease: settle,
      child: widget.builder(_scrollController),
    );

    return GtPopScope(
      canPop: !_isModal,
      onPopRequest: _onPopRequest,
      child: SizedBox.expand(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _measure(context, constraints);

            return BlockSemantics(
              blocking: _isModal,
              child: Stack(
                children: [
                  if (widget.showScrim)
                    Positioned.fill(
                      child: _GtTrayScrim(
                        progress: _controller.progress,
                        onTap: _controller.collapse,
                      ),
                    ),
                  AnimatedBuilder(
                    animation: _position,
                    builder: (context, child) {
                      final height = _heightAt(_position.value);

                      return Positioned(
                        left: 0,
                        right: 0,
                        bottom: height - _expandedHeight,
                        height: _expandedHeight,
                        child: Offstage(
                          offstage: height == 0,
                          child: _GtTraySurface(
                            progress: _position.value.clamp(0, 1).toDouble(),
                            child: child!,
                          ),
                        ),
                      );
                    },
                    child: CallbackShortcuts(
                      bindings: {
                        if (_isModal)
                          const SingleActivator(LogicalKeyboardKey.escape):
                              _controller.collapse,
                      },
                      child: FocusScope(
                        node: _focusScope,
                        canRequestFocus: _target != .dismissed,
                        child: panel,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Darkens the page behind a [GtTray] as it opens.
class _GtTrayScrim extends GtStatelessWidget {
  /// How far open the tray is, from 0 to 1.
  final ValueListenable<double> progress;

  /// Called when the scrim is tapped.
  final OnPressed onTap;

  /// Creates a [_GtTrayScrim].
  const _GtTrayScrim({required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = context.palette.faded.darker;

    return GenericListener<double>(
      valueListenable: progress,
      builder: (value) => IgnorePointer(
        ignoring: value == 0,
        child: GestureDetector(
          onTap: onTap,
          behavior: .opaque,
          // The handle offers the same to screen readers, by name.
          excludeFromSemantics: true,
          child: ColoredBox(color: color.setOpacity(.45 * value)),
        ),
      ),
    );
  }
}

/// The painted panel of a [GtTray], whose corners and shadow grow as it opens.
class _GtTraySurface extends GtStatelessWidget {
  /// How far open the tray is, from 0 to 1.
  final double progress;

  /// The panel's content.
  final Widget child;

  /// Creates a [_GtTraySurface].
  const _GtTraySurface({required this.progress, required this.child});

  @override
  Widget build(BuildContext context) {
    final shadows = context.shadows;
    final radius = Radius.lerp(context.radius2Xl, context.radius4Xl, progress)!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.bg.white,
        borderRadius: .vertical(top: radius),
        boxShadow: BoxShadow.lerpList(shadows.sm(), shadows.md(), progress),
      ),
      child: ClipRRect(
        borderRadius: .vertical(top: radius),
        child: RepaintBoundary(child: child),
      ),
    );
  }
}

/// The content of a [GtTray]: its handle and header, which always drag it,
/// above the scrolling content.
class _GtTrayPanel extends GtStatelessWidget {
  /// Names the panel for screen readers.
  final String label;

  /// Whether the tray is open, or opening.
  final bool isExpanded;

  /// Fixed content below the handle.
  final Widget? header;

  /// Called when the handle is tapped.
  final OnPressed onToggle;

  /// Called when a screen reader dismisses the tray. Null when it can't be.
  final OnPressed? onDismiss;

  /// Called when a finger lands on the handle or header.
  final OnPressed onGrab;

  /// Called with how far the finger has moved up.
  final OnChanged<double> onDrag;

  /// Called with the finger's upward speed as it lifts.
  final OnChanged<double> onRelease;

  /// The scrolling content.
  final Widget child;

  /// Creates a [_GtTrayPanel].
  const _GtTrayPanel({
    required this.label,
    required this.isExpanded,
    required this.header,
    required this.onToggle,
    required this.onDismiss,
    required this.onGrab,
    required this.onDrag,
    required this.onRelease,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: .transparency,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          GestureDetector(
            behavior: .opaque,
            excludeFromSemantics: true,
            onVerticalDragDown: (_) => onGrab(),
            onVerticalDragUpdate: (details) => onDrag(-details.delta.dy),
            onVerticalDragEnd: (details) =>
                onRelease(-details.velocity.pixelsPerSecond.dy),
            onVerticalDragCancel: () => onRelease(0),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Semantics(
                  onDismiss: onDismiss,
                  child: _GtTrayHandle(
                    label: label,
                    isExpanded: isExpanded,
                    onTap: onToggle,
                  ),
                ),
                ?header,
              ],
            ),
          ),
          Expanded(
            // Most of the content is below the page while collapsed, where
            // keyboard focus must not wander.
            child: ExcludeFocus(excluding: !isExpanded, child: child),
          ),
        ],
      ),
    );
  }
}

/// The bar at the top of a [GtTray], which opens and closes it when tapped.
class _GtTrayHandle extends GtStatelessWidget {
  /// Names the panel for screen readers.
  final String label;

  /// Whether the tray is open, or opening.
  final bool isExpanded;

  /// Called when the handle is tapped.
  final OnPressed onTap;

  /// Creates a [_GtTrayHandle].
  const _GtTrayHandle({
    required this.label,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GtTapTarget(
      child: GtInkWell(
        role: .disclosure,
        semanticsLabel: label,
        isExpanded: isExpanded,
        enableScaleEffect: false,
        onTap: onTap,
        child: Padding(
          padding: context.insets.symmetricDp(vertical: 10.px),
          child: Center(
            child: Container(
              width: context.dp(36.px),
              height: context.dp(4.px),
              decoration: BoxDecoration(
                color: context.palette.stroke.sub,
                borderRadius: context.borderRadiusFull,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives a [GtTray]'s content the scroll position that shares its drags with
/// the tray.
class _GtTrayScrollController extends ScrollController {
  /// The tray the content belongs to.
  final _GtTrayState tray;

  /// Creates a [_GtTrayScrollController].
  _GtTrayScrollController(this.tray);

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _GtTrayScrollPosition(
      tray: tray,
      // Always scrollable, so that content too short to scroll still drags the
      // tray, and clamped, as a bounce would fight the tray for the drag.
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      context: context,
      oldPosition: oldPosition,
    );
  }
}

/// A scroll position that hands a drag to the [GtTray] until it is fully open,
/// and again once the content is back at its top.
///
/// One gesture drives both, so there is no second recognizer to compete for
/// it and no break in the movement as it passes from one to the other.
class _GtTrayScrollPosition extends ScrollPositionWithSingleContext {
  /// The tray the content belongs to.
  final _GtTrayState tray;

  /// Whether the current gesture has the tray away from a resting state.
  bool _hasTray = false;

  /// Creates a [_GtTrayScrollPosition].
  _GtTrayScrollPosition({
    required this.tray,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  @override
  ScrollHoldController hold(VoidCallback holdCancelCallback) {
    if (!tray.isAtRest) {
      tray.grab();
      _hasTray = true;
    }
    return super.hold(holdCancelCallback);
  }

  @override
  void applyUserOffset(double delta) {
    final isPullingDown = delta > 0;
    final contentCanTakeIt = isPullingDown && pixels > minScrollExtent;
    if (tray.isFullyExpanded && contentCanTakeIt) {
      return super.applyUserOffset(delta);
    }

    _hasTray = true;
    final remaining = tray.dragBy(-delta);
    if (remaining > 0) super.applyUserOffset(-remaining);
  }

  @override
  void goBallistic(double velocity) {
    if (!_hasTray) return super.goBallistic(velocity);
    _hasTray = false;
    if (tray.isAtRest || tray.isFullyExpanded) {
      tray.settle(0);
      return super.goBallistic(velocity);
    }
    tray.settle(velocity);
    super.goBallistic(0);
  }
}
