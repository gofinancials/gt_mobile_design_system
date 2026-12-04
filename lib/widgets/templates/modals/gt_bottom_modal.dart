import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// An animated bottom modal container for displaying static content, custom child widgets, or tracking asynchronous tasks.
///
/// This widget can be used standalone or presented via overlay APIs (like [showModalBottomSheet]).
/// When driven by a [GtBottomModalController], it animates seamlessly between loading, success,
/// and error states without needing to dismiss and rebuild the modal.
class GtBottomModal extends StatefulWidget {
  /// The controller driving the modal's phase, set by [GtBottomModal.controller].
  final GtBottomModalController? _controller;

  /// The static content, set by [GtBottomModal.new].
  final GtBottomModalData? _data;

  /// The custom body, set by [GtBottomModal.child].
  final Widget? _child;

  /// Optional margin to apply around the modal container.
  ///
  /// Defaults to 18dp vertically and 16dp horizontally. The modal always sits
  /// above the system bottom inset reported by [MediaQuery], such as the
  /// Android navigation bar, so this margin is the gap above that inset.
  final EdgeInsetsGeometry? margin;

  /// The alignment of the modal within its parent.
  ///
  /// Defaults to [Alignment.bottomCenter].
  final AlignmentGeometry alignment;

  /// Creates a [GtBottomModal] that displays static [data].
  const GtBottomModal({
    required GtBottomModalData data,
    this.margin,
    super.key,
    this.alignment = .bottomCenter,
  }) : _data = data,
       _child = null,
       _controller = null;

  /// Creates a [GtBottomModal] whose state is managed dynamically by a [controller].
  const GtBottomModal.controller({
    required GtBottomModalController controller,
    this.margin,
    super.key,
    this.alignment = .bottomCenter,
  }) : _controller = controller,
       _child = null,
       _data = null;

  /// Creates a [GtBottomModal] that displays a custom [child] widget.
  const GtBottomModal.child({
    required Widget child,
    this.margin,
    super.key,
    this.alignment = .bottomCenter,
  }) : _controller = null,
       _data = null,
       _child = child;

  /// The controller managing this modal, if any.
  GtBottomModalController? get controller => _controller;

  /// The static data for this modal, if any.
  GtBottomModalData? get data => _data;

  /// Whether this modal is driven by a [GtBottomModalController].
  bool get hasController => _controller != null;

  /// The resolved title text.
  String get title {
    if (hasController) return controller!.title;
    return data!.title;
  }

  /// The resolved description text, or null if neither the controller nor the
  /// static data provides one.
  String? get description {
    return controller?.description ?? data?.description;
  }

  /// The resolved icon data, or null if neither the controller nor the static
  /// data provides one.
  AppImageData? get icon {
    return controller?.icon ?? data?.icon;
  }

  @override
  State<GtBottomModal> createState() => _GtBottomModalState();
}

/// The state for [GtBottomModal], which owns the entrance animations.
class _GtBottomModalState extends State<GtBottomModal>
    with TickerProviderStateMixin {
  /// Drives the entrance of the whole modal body.
  late AnimationController _titleController;

  /// Drives the entrance of the title and description block.
  late AnimationController _successController;

  /// Slides the modal body up into place.
  late Animation<Offset> _titleSlide;

  /// Fades the modal body in.
  late Animation<double> _titleFade;

  /// Slides the title and description block up into place.
  late Animation<Offset> _successSlide;

  /// Fades the title and description block in.
  late Animation<double> _successFade;

  @override
  void initState() {
    super.initState();
    _initAnimation();
  }

  /// Creates the entrance controllers and starts them.
  void _initAnimation() {
    _titleController = AnimationController(duration: 1.seconds, vsync: this);
    _successController = AnimationController(duration: 1.seconds, vsync: this);

    _titleSlide =
        Tween<Offset>(begin: const Offset(0.0, 0.05), end: Offset.zero).animate(
          CurvedAnimation(parent: _titleController, curve: Curves.easeOutCubic),
        );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeInOut),
    );

    _successSlide =
        Tween<Offset>(begin: const Offset(0.0, 0.45), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _successController,
            curve: Curves.easeOutCubic,
          ),
        );
    _successFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.easeInOut),
    );
  }

  /// Whether the entrance has started.
  bool _entered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Started here rather than in initState, which cannot read the
    // MediaQuery, so the entrance already honours reduced motion.
    final duration = context.motionDuration(1.seconds);
    _titleController.duration = duration;
    _successController.duration = duration;
    if (_entered) return;
    _entered = true;
    _titleController.forward();
    _successController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget._child != null || !widget.hasController) {
      return Semantics(
        // A modal is a new context. scopesRoute plus namesRoute is what makes
        // iOS and Android announce the change and move focus into it instead
        // of leaving the user stranded on the page behind.
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: widget._child != null ? null : widget.title,
        child: Material(
          type: .transparency,
          child: GestureDetector(
            behavior: .opaque,
            onTap: context.pop,
            // A dismiss scrim. Announcing the whole backdrop as a tappable
            // element would put a meaningless stop in front of the modal's own
            // content.
            excludeFromSemantics: true,
            child: Align(
              alignment: widget.alignment,
              child: Builder(
                builder: (context) {
                  if (widget._child != null) {
                    return _GtModalBodyWithChild(
                      margin: widget.margin,
                      child: widget._child!,
                    );
                  }

                  return _GtModalBody(
                    titleSlide: _titleSlide,
                    titleFade: _titleFade,
                    successSlide: _successSlide,
                    successFade: _successFade,
                    title: widget.title,
                    icon: _GtBottomModalIconWidget(
                      GtBottomModalPhase.idle,
                      icon: widget.icon,
                    ),
                    description: widget.description,
                    margin: widget.margin,
                  );
                },
              ),
            ),
          ),
        ),
      );
    }

    final controller = widget.controller!;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final isLoading = controller.isLoading;

        Widget child = Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: controller.title,
          child: GtAnnouncement(
            // The modal animates between loading, success, and error without
            // any navigation happening, so nothing else would tell a screen
            // reader user that the task finished. Only the title and the
            // outcome are spoken: a live region over the whole sheet would
            // read every progress tick.
            message: isLoading
                ? controller.title
                : [
                    controller.title,
                    controller.description,
                  ].where((part) => part.hasValue).join('. '),
            child: Material(
              type: .transparency,
              // The same dismiss scrim as the static modal. While the task is
              // loading the IgnorePointer below swallows the tap, so it only
              // closes a finished modal, along the path a downward drag takes.
              child: GestureDetector(
                behavior: .opaque,
                onTap: context.pop,
                excludeFromSemantics: true,
                child: Align(
                  alignment: widget.alignment,
                  child: _GtModalBody(
                    titleSlide: _titleSlide,
                    titleFade: _titleFade,
                    successSlide: _successSlide,
                    successFade: _successFade,
                    title: controller.title,
                    icon: _GtBottomModalIconWidget(
                      controller.phase,
                      icon: controller.icon,
                    ),
                    description: controller.description,
                    margin: widget.margin,
                    // Progress only stands in for the description while the task
                    // runs; once it completes, the description carries the
                    // outcome, which on a failure is the error message.
                    progress: isLoading && controller.hasProgress
                        ? "${controller.percentage}%"
                        : null,
                  ),
                ),
              ),
            ),
          ),
        );

        if (isLoading) {
          child = GtPopScope(child: IgnorePointer(child: child));
        }

        return child;
      },
    );
  }
}

/// Internal widget that renders the modal container, animations, and typography.
class _GtModalBody extends GtStatelessWidget {
  /// The animation driving the upward slide transition of the title.
  final Animation<Offset> titleSlide;

  /// The animation driving the fade-in transition of the title.
  final Animation<double> titleFade;

  /// The animation driving the upward slide transition of the success/error content.
  final Animation<Offset> successSlide;

  /// The animation driving the fade-in transition of the success/error content.
  final Animation<double> successFade;

  /// The main title text.
  final String title;

  /// An optional description text.
  final String? description;

  /// An optional progress text (e.g. "45%"). Overrides the description if provided.
  ///
  /// A controller-driven modal only passes this while its task is loading.
  final String? progress;

  /// Margin applied around the modal container.
  final EdgeInsetsGeometry? margin;

  /// The icon widget to display above the title.
  final Widget? icon;

  /// Creates a [_GtModalBody].
  const _GtModalBody({
    required this.titleSlide,
    required this.titleFade,
    required this.successSlide,
    required this.successFade,
    required this.title,
    this.progress,
    this.icon,
    this.description,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final resolvedMargin =
        margin ??
        context.insets.symmetricDp(vertical: 18.px, horizontal: 16.px);
    final header = GtText(
      title.upper,
      // The sheet's heading, read in its own case.
      semanticsLabel: title,
      headingLevel: 2,
      style: context.textStyles.button(),
      textAlign: TextAlign.center,
    );
    TextStyle subStyle = context.textStyles.bodyXs(
      color: palette.text.darkerSub,
    );
    final resolvedDescription = progress ?? description;

    if (progress.hasValue) {
      subStyle = context.textStyles.bodyXs(
        color: palette.text.sub,
        weight: .w500,
      );
    }

    return SafeArea(
      top: false,
      // The drag is left out of the semantics tree: there it would offer
      // scroll actions that close the sheet. A screen reader closes it with
      // its dismiss gesture instead, such as the two-finger scrub on iOS.
      child: Semantics(
        onDismiss: context.pop,
        child: GestureDetector(
          excludeFromSemantics: true,
          onVerticalDragEnd: (details) {
            if (details.velocity.pixelsPerSecond.dy < 0.0) return;
            context.pop();
          },
          child: Container(
            constraints: BoxConstraints(maxWidth: 500),
            width: double.infinity,
            margin: resolvedMargin,
            padding: context.insets.symmetricDp(
              horizontal: 52.px,
              vertical: 8.px,
            ),
            decoration: BoxDecoration(
              color: palette.bg.white,
              borderRadius: context.borderRadius4Xl,
            ),
            child: SlideTransition(
              position: titleSlide,
              child: FadeTransition(
                opacity: titleFade,
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .center,
                  children: [
                    const GtBottomModalHandle(),
                    ?icon,
                    const GtGap.yBase(),
                    Flexible(
                      child: Builder(
                        builder: (_) {
                          return SlideTransition(
                            position: successSlide,
                            child: FadeTransition(
                              opacity: successFade,
                              child: Column(
                                mainAxisSize: .min,
                                crossAxisAlignment: .center,
                                children: [
                                  header,
                                  if (resolvedDescription.hasValue)
                                    GtRichText(
                                      resolvedDescription,
                                      style: subStyle,
                                      textAlign: TextAlign.center,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const GtGap.ySectionSm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Internal widget that renders a modal container wrapping a custom child widget.
class _GtModalBodyWithChild extends GtStatelessWidget {
  /// The child widget displayed inside the modal.
  final Widget child;

  /// Margin applied around the modal container.
  final EdgeInsetsGeometry? margin;

  /// Creates a [_GtModalBodyWithChild].
  const _GtModalBodyWithChild({required this.child, this.margin});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final resolvedMargin =
        margin ??
        context.insets.symmetricDp(vertical: 18.px, horizontal: 16.px);

    return SafeArea(
      top: false,
      // The drag is left out of the semantics tree: there it would offer
      // scroll actions that close the sheet. A screen reader closes it with
      // its dismiss gesture instead, such as the two-finger scrub on iOS.
      child: Semantics(
        onDismiss: context.pop,
        child: GestureDetector(
          excludeFromSemantics: true,
          onVerticalDragEnd: (details) {
            if (details.velocity.pixelsPerSecond.dy < 0.0) return;
            context.pop();
          },
          child: Container(
            constraints: BoxConstraints(maxWidth: 500),
            width: double.infinity,
            margin: resolvedMargin,
            padding: context.insets.symmetricDp(vertical: 8.px),
            decoration: BoxDecoration(
              color: palette.bg.white,
              borderRadius: context.borderRadius4Xl,
            ),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .center,
              children: [
                const GtBottomModalHandle(),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Resolves leading icon/loader for the current phase.
class _GtBottomModalIconWidget extends StatelessWidget {
  /// The current phase of the modal (idle, loading, success, error).
  final GtBottomModalPhase phase;

  /// An optional custom icon to display when the phase is idle.
  final AppImageData? icon;

  /// Creates a [_GtBottomModalIconWidget] for the given [phase].
  const _GtBottomModalIconWidget(this.phase, {this.icon});

  @override
  Widget build(BuildContext context) {
    Widget child = const GtGap.ySectionSm();

    final size = context.dp(36.px);

    if (icon != null) {
      child = GtImage(
        image: icon,
        width: size,
        height: size,
        isDecorative: true,
      );
    }

    return switch (phase) {
      .loading => GtSpinner(size: size),
      .success => GtSvg(
        GtVectorIllustrations.success.adapt(context),
        width: size,
        height: size,
        isDecorative: true,
      ),
      .error => GtSvg(
        GtVectorIllustrations.failed.adapt(context),
        width: size,
        height: size,
        isDecorative: true,
      ),
      _ => child,
    };
  }
}

/// Renders the top drag handle pill for the modal.
class GtBottomModalHandle extends StatelessWidget {
  /// Creates a [GtBottomModalHandle].
  const GtBottomModalHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .topCenter,
      child: Container(
        margin: context.insets.onlyDp(bottom: 16.px),
        width: context.dp(32.px),
        height: context.dp(4.px),
        decoration: BoxDecoration(
          color: context.palette.stroke.sub,
          borderRadius: context.borderRadiusXxs,
        ),
      ),
    );
  }
}
