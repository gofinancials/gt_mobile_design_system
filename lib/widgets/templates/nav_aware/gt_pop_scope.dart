import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Asks before a back press on the root page closes the app.
///
/// While its route is the first in the navigator, back presents a confirmation
/// dialog that closes the app once accepted. Opened over another route, it lets
/// back return to that route without asking.
///
/// The [child] keeps its state whether or not a sheet or screen is open over
/// it.
class GtRootPopScope extends GtStatefulWidget {
  /// The page to guard.
  final Widget child;

  /// Creates a [GtRootPopScope].
  const GtRootPopScope({super.key, required this.child});

  @override
  State<GtRootPopScope> createState() => _GtRootPopScopeState();
}

class _GtRootPopScopeState extends State<GtRootPopScope>
    with GtConfirmDialogMixin {
  @override
  Widget build(BuildContext context) {
    // The route's own [ModalRoute.canPop] counts only what lies below it. The
    // navigator's also counts a sheet open above, and nothing redraws this once
    // that sheet closes, so back would then close the app without asking.
    final canPop = ModalRoute.canPopOf(context) ?? false;

    // Always a [PopScope], as swapping it out would rebuild the child's state.
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        // Another scope on the route can refuse the pop, which reports here too.
        if (didPop || canPop) return;
        confirmAction(
          context,
          onContinue: GtRouter.closeApp,
          title: "closeApp".tr(),
          description: "closeAppQuestion".tr(),
        );
      },
      child: widget.child,
    );
  }
}

/// Decides whether the route it sits on can be popped, and reports each attempt.
class GtPopScope extends GtStatefulWidget {
  /// The content of the route.
  final Widget child;

  /// Whether back may pop the route. Defaults to true.
  final bool canPop;

  /// Called after each attempt to pop the route, with whether it popped and the
  /// result it popped with.
  final OnChanged2<bool, Object?>? onPopRequest;

  /// Creates a [GtPopScope].
  const GtPopScope({
    super.key,
    required this.child,
    this.canPop = true,
    this.onPopRequest,
  });

  @override
  State<GtPopScope> createState() => _GtopScopeState();
}

class _GtopScopeState extends State<GtPopScope> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.canPop,
      onPopInvokedWithResult: widget.onPopRequest,
      child: widget.child,
    );
  }
}
