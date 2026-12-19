import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Shows a tooltip card over the page, pointing at the widget that opened it.
///
/// Usually opened through [GtTooltipWrapper]. A screen reader treats the
/// tooltip as a new context: it reads the title, keeps focus inside the card
/// until it is closed, and closes it with its dismiss gesture.
class GtTooltip extends GtOverlay {
  /// The overlay entry while the tooltip is shown.
  OverlayEntry? _entry;

  /// Whether [_entry] is in the overlay.
  bool _inserted = false;

  /// Creates a [GtTooltip] for the overlay above [context].
  GtTooltip.of(super.context);

  /// Shows a tooltip with [title] and [message] beside the anchor.
  ///
  /// [anchorWidget] is drawn again above the scrim, over the original found
  /// through [anchorContext], so it stays visible while the page dims.
  void show(
    String title, {
    required String message,
    required Widget anchorWidget,
    required BuildContext anchorContext,
  }) {
    runThrowableTask(() {
      if (_entry != null || _inserted) return;
      super.closeExistingOverlays();

      _entry = buildEntry((context) {
        final pos = anchorContext.overlayPosition(context);
        // Hides the page behind from a screen reader, so focus stays in the
        // tooltip until it is closed.
        return BlockSemantics(
          child: GestureDetector(
            onTap: close,
            // A dismiss scrim rather than a control; the tooltip carries its
            // own close action.
            excludeFromSemantics: true,
            child: Semantics(
              // A tooltip is a new context laid over the page. Without route
              // semantics it appears with no announcement and the user's
              // focus stays behind it.
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: title,
              onDismiss: close,
              child: Material(
                color: context.palette.bg.strong.setOpacity(0.17),
                child: GtTooltipWidget(
                  title,
                  message: message,
                  anchorPosition: pos.anchorPosition,
                  anchorRect: pos.anchorRect,
                  onClose: close,
                  anchorWidget: anchorWidget,
                  overlayBoxConstraints: pos.overlayBoxConstraints,
                ),
              ),
            ),
          ),
        );
      });
      _inserted = true;
      super.present(entry: _entry!, instance: this);
    }, onError: close);
  }

  /// Closes the tooltip, if it is shown.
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

/// The card, pointer and redrawn anchor that [GtTooltip] lays over the page.
class GtTooltipWidget extends GtStatelessWidget {
  /// The tooltip's title.
  final String title;

  /// The tooltip's explanation, beneath [title].
  final String message;

  /// The anchor's top-left corner in the overlay.
  final Offset anchorPosition;

  /// The anchor's bounds in the overlay.
  final Rect anchorRect;

  /// Called when the card's close button is pressed.
  final OnPressed onClose;

  /// The anchor, drawn again over the scrim. It is hidden from screen
  /// readers, which already read it on the page.
  final Widget anchorWidget;

  /// The constraints the overlay lays its content out in.
  final BoxConstraints overlayBoxConstraints;

  /// Creates a [GtTooltipWidget].
  const GtTooltipWidget(
    this.title, {
    required this.message,
    required this.anchorPosition,
    required this.onClose,
    required this.anchorWidget,
    required this.anchorRect,
    required this.overlayBoxConstraints,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final offset = anchorPosition;
    final size = anchorRect.size;
    final screenHeight = context.height;

    // Determine if the widget is in the upper half of the screen
    final isCloserToTop = offset.dy < (screenHeight / 2);

    // Vertical spacing
    final tipSpacing = context.dp(9.px);
    final cardSpacing = context.dp(15.px);

    // Calculate vertical positions based on the widget's location
    final topPositionForTip = offset.dy + size.height + tipSpacing;
    final topPositionForCard = offset.dy + size.height + cardSpacing;

    final bottomPositionForTip = (screenHeight - offset.dy) + tipSpacing;
    final bottomPositionForCard = (screenHeight - offset.dy) + cardSpacing;

    // Calculate horizontal positions to center the tip and keep the card on screen
    final tipOffset = anchorRect.left + (size.width * .9);

    return ConstrainedBox(
      constraints: overlayBoxConstraints,
      child: Stack(
        children: [
          Positioned.fromRect(
            rect: anchorRect,
            child: ExcludeSemantics(child: anchorWidget),
          ),
          Positioned(
            top: isCloserToTop ? topPositionForTip : null,
            bottom: !isCloserToTop ? bottomPositionForTip : null,
            left: tipOffset,
            child: Transform.rotate(
              angle: pi / 4,
              child: DecoratedBox(
                decoration: BoxDecoration(color: context.palette.bg.white),
                child: GtSquareBox(size: 20),
              ),
            ),
          ),
          Positioned(
            top: isCloserToTop ? topPositionForCard : null,
            bottom: !isCloserToTop ? bottomPositionForCard : null,
            left: anchorRect.left - context.dp(16.px),
            child: GtCard(
              padding: context.insets.allDp(12.px),
              borderRadius: context.borderRadiusXl,
              color: context.palette.bg.white,
              constraints: BoxConstraints(maxWidth: 272),
              child: GtBaseListTileTemplate(
                title: GtText(title),
                subtitle: GtText(
                  message,
                  style: context.textStyles.bodyXs(
                    color: context.palette.text.darkerSub,
                  ),
                ),
                spacing: context.spacingMd,
                leading: GtIcon(GtIcons.circleInfo, variant: .soft),
                trailing: GtCancelButton(onTap: onClose, size: .small),
                crossAxisAlignment: .start,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a [GtTooltip] about [child] when it is tapped.
///
/// A screen reader meets [child] as a button named by [semanticsLabel], which
/// opens the tooltip.
class GtTooltipWrapper extends GtStatefulWidget {
  /// The widget the tooltip explains, such as an info icon.
  final Widget child;

  /// The tooltip's title.
  final String tooltipTitle;

  /// The tooltip's explanation.
  final String tooltipMessage;

  /// The name a screen reader gives the trigger, already localised.
  ///
  /// Defaults to [tooltipTitle], so an info icon beside "Transfer limit"
  /// reads as "Transfer limit, button".
  final String? semanticsLabel;

  /// Creates a [GtTooltipWrapper].
  const GtTooltipWrapper({
    super.key,
    required this.child,
    required this.tooltipTitle,
    required this.tooltipMessage,
    this.semanticsLabel,
  });

  @override
  State<StatefulWidget> createState() => _GtTooltipWrapperState();
}

/// The state for [GtTooltipWrapper], which owns the tooltip and closes it
/// when the route changes.
class _GtTooltipWrapperState extends State<GtTooltipWrapper> with RouteAware {
  /// The tooltip, created after the first frame.
  GtTooltip? _tooltip;

  /// Closes the tooltip, if it is shown.
  void _closeTooltip() => _tooltip?.close();

  @override
  void didPop() {
    _closeTooltip();
    super.didPop();
  }

  @override
  void didPushNext() {
    _closeTooltip();
    super.didPushNext();
  }

  @override
  void didPopNext() {
    _closeTooltip();
    super.didPopNext();
  }

  @override
  void dispose() {
    _closeTooltip();
    super.dispose();
  }

  @override
  Widget build(BuildContext parentContext) {
    return UnconstrainedBox(
      child: LayoutBuilder(
        key: ValueKey("gt-tooltip-layout-builder"),
        builder: (context, constraints) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_tooltip != null) return;
            _tooltip = GtTooltip.of(context);
          });
          void show() {
            _tooltip?.show(
              widget.tooltipTitle,
              message: widget.tooltipMessage,
              anchorWidget: widget.child,
              anchorContext: context,
            );
          }

          // A named button for screen readers; the bare tap-down detector
          // offered neither a role nor a name.
          return Semantics(
            container: true,
            button: true,
            label: widget.semanticsLabel ?? widget.tooltipTitle,
            excludeSemantics: true,
            onTap: show,
            child: GestureDetector(
              key: Key("gt-tooltip-getsture-detector"),
              excludeFromSemantics: true,
              onTapDown: (_) => show(),
              child: widget.child,
            ),
          );
        },
      ),
    );
  }
}
