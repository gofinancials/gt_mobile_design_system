import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// One step of a [GtStepSheet]: a title for the header and the content below.
///
/// A step is identified by its instance, so create one each time the flow
/// moves on rather than sharing a constant between two places in it.
class GtSheetStep {
  /// The title drawn in the sheet's header while this step is current.
  final String title;

  /// Builds the step's content, given the controller that moves the flow.
  final ValueBuilder<GtStepSheetController> builder;

  /// Whether content taller than the sheet scrolls. Defaults to true.
  ///
  /// Turn this off for content that scrolls on its own, such as a [ListView],
  /// which is then given the sheet's height to fill.
  final bool isScrollable;

  /// Creates a [GtSheetStep].
  GtSheetStep({
    required this.title,
    required this.builder,
    this.isScrollable = true,
  });
}

/// Moves a [GtStepSheet] between its steps.
///
/// The sheet creates and disposes of its own controller and hands it to every
/// [GtSheetStep.builder]. Calls made after the sheet has closed do nothing, so
/// a request that finishes late can still call [push] or [replaceAll] safely.
class GtStepSheetController extends ChangeNotifier {
  /// The steps visited so far, with the current one last.
  final List<GtSheetStep> _steps;

  /// Whether [dispose] has run.
  bool _isDisposed = false;

  /// Creates a [GtStepSheetController] showing [initialStep].
  GtStepSheetController({required GtSheetStep initialStep})
    : _steps = [initialStep];

  /// The steps visited so far, with the current one last.
  List<GtSheetStep> get steps => List.unmodifiable(_steps);

  /// The step on screen.
  GtSheetStep get current => _steps.last;

  /// Whether there is an earlier step to return to.
  bool get canGoBack => _steps.length > 1;

  /// Moves forward to [step], keeping the current one to return to.
  void push(GtSheetStep step) {
    if (_isDisposed) return;
    assert(!_steps.contains(step), 'This step is already part of the flow.');
    _steps.add(step);
    notifyListeners();
  }

  /// Returns to the previous step, or does nothing on the first.
  void back() {
    if (_isDisposed || !canGoBack) return;
    _steps.removeLast();
    notifyListeners();
  }

  /// Moves to [step] and forgets every step before it.
  ///
  /// Use it where going back would be wrong, such as from the outcome of a
  /// submission to the form that sent it.
  void replaceAll(GtSheetStep step) {
    if (_isDisposed) return;
    _steps
      ..clear()
      ..add(step);
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// A floating bottom sheet that walks through a flow one step at a time.
///
/// The sheet stays in place while its height follows each step's content.
/// Earlier steps stay mounted, so what was typed in them is still there on
/// the way back.
///
/// Going back, by the header's back button or the system one, returns to the
/// previous step and closes the sheet from the first. A tap outside the sheet
/// does the same, so it never discards a flow already under way. The header's
/// close button and a downward drag close the sheet from any step.
///
/// Present it with [GtBottomSheetMixin.showStepSheet]. To close it with a
/// result from inside a step, pop the navigator with that result.
class GtStepSheet<T> {
  /// Creates a [GtStepSheet] that opens on [initialStep].
  const GtStepSheet({
    required this.initialStep,
    this.isDismissable = true,
    this.canDragToClose = true,
    this.useRootNavigator = true,
    this.maxHeightFraction = .9,
  });

  /// The step the sheet opens on.
  final GtSheetStep initialStep;

  /// Whether a tap outside the sheet goes back or closes it.
  final bool isDismissable;

  /// Whether dragging the sheet down closes it.
  final bool canDragToClose;

  /// Whether the sheet is pushed onto the root navigator.
  final bool useRootNavigator;

  /// The most of the screen's height the sheet may take.
  final double maxHeightFraction;

  /// Presents the sheet, resolving to the value it is popped with.
  Future<T?> present(BuildContext context) {
    // Floating sheets are Material ones on every platform. The attached sheet
    // is a fixed-height Cupertino page on iOS, which cannot follow a step.
    return GtBottomSheet<T>(
      context: context,
      floating: true,
      isScrollable: true,
      minHeightFraction: 0,
      maxHeightFraction: maxHeightFraction,
      isDismissable: isDismissable,
      canDragToClose: canDragToClose,
      useRootNavigator: useRootNavigator,
      modalWidget: _GtStepSheetView(initialStep: initialStep),
    ).present(context);
  }
}

/// The content of a [GtStepSheet]: a fixed header over the animated steps.
class _GtStepSheetView extends GtStatefulWidget {
  /// The step the sheet opens on.
  final GtSheetStep initialStep;

  /// Creates a [_GtStepSheetView].
  const _GtStepSheetView({required this.initialStep});

  @override
  State<_GtStepSheetView> createState() => _GtStepSheetViewState();
}

/// Owns the flow's controller and the transition between its steps.
class _GtStepSheetViewState extends State<_GtStepSheetView>
    with SingleTickerProviderStateMixin {
  /// Moves the sheet between steps.
  late final GtStepSheetController _controller;

  /// Runs 0 → 1 each time the current step changes.
  late final AnimationController _transition;

  /// Keeps the steps' state if [_GtStepSheetBody] gains or loses its
  /// animated wrapper while the sheet is open.
  final GlobalKey _bodyKey = GlobalKey();

  /// The step on screen.
  late GtSheetStep _current;

  /// The step on its way out, until its transition ends.
  GtSheetStep? _outgoing;

  @override
  void initState() {
    super.initState();
    _current = widget.initialStep;
    _controller = GtStepSheetController(initialStep: _current)
      ..addListener(_onStepChanged);
    _transition = AnimationController(
      vsync: this,
      duration: GtMotion.fluid,
      value: 1,
    )..addStatusListener(_onTransitionStatus);
  }

  @override
  void dispose() {
    _transition.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Starts the transition from the step on screen to the controller's.
  void _onStepChanged() {
    context.resetFocus();
    final shouldAnimate = !context.reduceMotion;
    setState(() {
      _outgoing = shouldAnimate ? _current : null;
      _current = _controller.current;
    });
    if (shouldAnimate) {
      _transition.forward(from: 0);
      return;
    }
    _transition.value = 1;
  }

  /// Drops the outgoing step once it has faded away.
  void _onTransitionStatus(AnimationStatus status) {
    if (!status.isCompleted || _outgoing == null) return;
    setState(() => _outgoing = null);
  }

  /// Whether one step is still giving way to the next.
  bool get _isChanging => _outgoing != null;

  /// Sends a refused pop, such as the system back button, to the last step.
  ///
  /// Refused outright while the step is changing: the second half of a double
  /// tap can land where the sheet has just shrunk away, which would undo the
  /// step or close the sheet.
  void _onPopRequest(bool didPop, Object? _) {
    if (didPop || _isChanging) return;
    _controller.back();
  }

  @override
  Widget build(BuildContext context) {
    Widget? backButton;
    if (_controller.canGoBack) {
      backButton = GtBackButton(size: .small, action: _controller.back);
    }

    return GtPopScope(
      canPop: !_controller.canGoBack && !_isChanging,
      onPopRequest: _onPopRequest,
      child: _GtStepSheetKeyboardInset(
        child: Column(
          mainAxisSize: .min,
          children: [
            GtAnnouncement(
              message: _current.title,
              announceInitial: false,
              child: GtModalAppBar(title: _current.title, leading: backButton),
            ),
            Flexible(
              child: _GtStepSheetBody(
                bodyKey: _bodyKey,
                controller: _controller,
                current: _current,
                outgoing: _outgoing,
                transition: _transition,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lifts a [GtStepSheet]'s content clear of the keyboard.
class _GtStepSheetKeyboardInset extends GtStatelessWidget {
  /// The sheet's content.
  final Widget child;

  /// Creates a [_GtStepSheetKeyboardInset].
  const _GtStepSheetKeyboardInset({required this.child});

  @override
  Widget build(BuildContext context) {
    // The card already floats this far above the bottom edge, so only the
    // part of the keyboard that reaches past it is set aside.
    final cardOffset =
        MediaQuery.viewPaddingOf(context).bottom + context.dp(18.px);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: math.max(0, keyboard - cardOffset)),
      child: child,
    );
  }
}

/// Stacks a [GtStepSheet]'s steps, taking the height of the current one.
class _GtStepSheetBody extends GtStatelessWidget {
  /// Identifies the stack of steps wherever it sits in the tree.
  final GlobalKey bodyKey;

  /// The controller handed to each step.
  final GtStepSheetController controller;

  /// The step on screen.
  final GtSheetStep current;

  /// The step on its way out, if any.
  final GtSheetStep? outgoing;

  /// Runs 0 → 1 as [current] takes over from [outgoing].
  final Animation<double> transition;

  /// Creates a [_GtStepSheetBody].
  const _GtStepSheetBody({
    required this.bodyKey,
    required this.controller,
    required this.current,
    required this.outgoing,
    required this.transition,
  });

  /// Every step to keep mounted: those visited, and one just left behind.
  Set<GtSheetStep> get _mounted => {...controller.steps, ?outgoing};

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Widget steps = Stack(
          key: bodyKey,
          children: [
            for (final step in _mounted)
              _GtStepSheetPage(
                key: ObjectKey(step),
                step: step,
                controller: controller,
                maxHeight: constraints.maxHeight,
                isCurrent: step == current,
                isOutgoing: step == outgoing && step != current,
                isSettled: step == current && outgoing == null,
                transition: transition,
              ),
          ],
        );
        if (context.reduceMotion) return steps;

        return AnimatedSize(
          duration: GtMotion.fluid,
          curve: Curves.easeOutCubic,
          alignment: .topCenter,
          child: steps,
        );
      },
    );
  }
}

/// A single mounted step of a [GtStepSheet].
///
/// Only the current step takes part in layout, so the sheet heads straight for
/// its height rather than that of the taller of two steps. Steps that are not
/// current take no touches, focus or screen reader attention.
class _GtStepSheetPage extends GtStatelessWidget {
  /// The step to draw.
  final GtSheetStep step;

  /// The controller handed to the step.
  final GtStepSheetController controller;

  /// The most height the step may take.
  final double maxHeight;

  /// Whether the step is the one on screen.
  final bool isCurrent;

  /// Whether the step is fading out.
  final bool isOutgoing;

  /// Whether the step has finished coming in and can be touched.
  ///
  /// Until then the second half of a double tap on the last step's button
  /// would press whatever the new step has in the same place.
  final bool isSettled;

  /// Runs 0 → 1 as the current step comes in.
  final Animation<double> transition;

  /// Creates a [_GtStepSheetPage].
  const _GtStepSheetPage({
    super.key,
    required this.step,
    required this.controller,
    required this.maxHeight,
    required this.isCurrent,
    required this.isOutgoing,
    required this.isSettled,
    required this.transition,
  });

  /// The step's opacity: gone early on the way out, and in just after.
  Animation<double> get _opacity {
    if (isCurrent) {
      return transition.drive(CurveTween(curve: const Interval(.2, .8)));
    }
    return ReverseAnimation(
      transition.drive(CurveTween(curve: const Interval(0, .4))),
    );
  }

  /// The step's scale, growing slightly as it comes in.
  Animation<double> get _scale {
    if (!isCurrent) return kAlwaysCompleteAnimation;
    return transition.drive(
      Tween<double>(
        begin: .96,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A Positioned with no edges set is laid out in the Stack's flow, which
    // lets a step move in and out of it without losing its state.
    final double? edge = isCurrent ? null : 0;
    final isVisible = isCurrent || isOutgoing;

    Widget content = Builder(builder: (_) => step.builder(controller));
    if (step.isScrollable) {
      content = SingleChildScrollView(primary: false, child: content);
    }

    return Positioned(
      top: edge,
      left: edge,
      right: edge,
      child: Offstage(
        offstage: !isVisible,
        child: TickerMode(
          enabled: isVisible,
          child: ExcludeFocus(
            excluding: !isCurrent,
            child: ExcludeSemantics(
              excluding: !isCurrent,
              child: IgnorePointer(
                ignoring: !isSettled,
                child: FadeTransition(
                  opacity: _opacity,
                  child: ScaleTransition(
                    scale: _scale,
                    alignment: .topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: double.infinity,
                        maxHeight: maxHeight,
                      ),
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
