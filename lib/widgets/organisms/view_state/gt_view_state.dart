import 'package:flutter/widgets.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A base class for spacers used in [GtViewStateWidget].
sealed class GtViewStateSpacer extends GtStatelessWidget {
  /// Creates a [GtViewStateSpacer].
  const GtViewStateSpacer({super.key});
}

/// A spacer that uses a [GtGap] to provide spacing.
final class GtViewStateGapSpacer extends GtViewStateSpacer {
  /// The [GtGap] used for spacing.
  final GtGap child;

  /// Creates a [GtViewStateGapSpacer].
  const GtViewStateGapSpacer(this.child, {super.key});

  @override
  Widget build(BuildContext context) => child;
}

/// A spacer that uses a [GtSizedBox] to provide spacing.
final class GtViewStateSizedBoxSpacer extends GtViewStateSpacer {
  /// The [GtSizedBox] used for spacing.
  final GtSizedBox child;

  /// Creates a [GtViewStateSizedBoxSpacer].
  const GtViewStateSizedBoxSpacer(this.child, {super.key});

  @override
  Widget build(BuildContext context) => child;
}

/// A spacer that expands to fill available space using a [Spacer].
final class GtViewStateFillSpacer extends GtViewStateSpacer {
  /// Creates a [GtViewStateFillSpacer].
  const GtViewStateFillSpacer({super.key});

  @override
  Widget build(BuildContext context) => const Spacer();
}

/// A widget that displays a generic view state.
///
/// This is typically used for empty states, error states, or other informational
/// states that require an icon, a title, a description, and optionally a
/// call-to-action button.
class GtViewStateWidget extends GtStatelessWidget {
  /// The primary title text of the view state.
  final String title;

  /// The callback to execute when the call-to-action button is pressed.
  ///
  /// If provided, [actionText] should typically be provided as well.
  final OnPressed? onActionPressed;

  /// The icon to display above the title.
  final AppImageData? icon;

  /// An optional custom graphic to display above the title.
  ///
  /// This can be any widget, including an animation. When provided, it takes
  /// precedence over [icon]. The caller owns its sizing and semantics.
  final Widget? graphic;

  /// The descriptive text displayed below the title.
  final String? description;

  /// The text to display on the call-to-action button.
  final String? actionText;

  /// An optional icon drawn before [actionText] on the call-to-action button,
  /// such as a plus on a "New invoice" action.
  final IconData? actionLeading;

  /// The spacing between the graphic or icon and the title.
  ///
  /// Defaults to `GtGap.yLg()`. Can be customized with a [GtViewStateSpacer].
  final GtViewStateSpacer? gapToTitle;

  /// The spacing between the title and the description.
  ///
  /// Defaults to `GtGap.yMd()`. Can be customized with a [GtViewStateSpacer].
  final GtViewStateSpacer? gapToDescription;

  /// The spacing between the description (or title) and the action button.
  ///
  /// Defaults to `GtGap.yLg()`. Can be customized with a [GtViewStateSpacer].
  final GtViewStateSpacer? gapToAction;

  /// The size of the icon.
  ///
  /// Defaults to 124.
  final double? iconSize;

  /// The alignment of the entire view state content within its parent.
  ///
  /// Defaults to `Alignment.center`.
  final AlignmentGeometry alignment;

  /// The text style to apply to the title.
  ///
  /// Defaults to `context.textStyles.h6()`.
  final TextStyle? titleStyle;

  /// The text style to apply to the description.
  ///
  /// Defaults to `context.textStyles.bodyS()` with a secondary color.
  final TextStyle? descriptionStyle;

  /// Defines the text capitalization behavior for the title.
  final GtTextCase titleCase;

  /// The most lines the title wraps onto before it is cut with an ellipsis.
  ///
  /// Defaults to 2. Raise it where a long title sits in a large style, such as
  /// an outcome sheet's h4 headline on a narrow phone; null never cuts it.
  final int? titleMaxLines;

  /// The visual variant of the call-to-action button.
  ///
  /// Defaults to `GtButtonVariant.primary`.
  final GtButtonVariant? actionVariant;

  /// The size of the call-to-action button.
  ///
  /// Defaults to `GtButtonSize.xsmall`.
  final GtButtonSize? actionSize;

  /// The alignment of the call-to-action button.
  final AlignmentGeometry? actionAlignment;

  /// The heading level a screen reader gives the title, from 1 to 6.
  ///
  /// Defaults to 2: the state usually sits under a screen or sheet title.
  /// Null reads the title as plain text.
  final int? titleHeadingLevel;

  /// Whether a screen reader speaks the title and description as soon as the
  /// state is shown.
  ///
  /// Turn it on where the state replaces content in place, such as a list
  /// that comes back empty or a load that fails, so the change is heard
  /// without hunting for it. Leave it off on a screen or sheet of its own,
  /// which a screen reader already reads as it opens. Defaults to false.
  final bool announceOnShow;

  /// Creates a [GtViewStateWidget].
  const GtViewStateWidget({
    super.key,
    this.gapToAction,
    this.gapToDescription,
    this.gapToTitle,
    this.description,
    required this.title,
    this.onActionPressed,
    this.icon,
    this.graphic,
    this.iconSize,
    this.alignment = .center,
    this.descriptionStyle,
    this.titleStyle,
    this.actionAlignment,
    this.actionSize,
    this.actionVariant,
    this.actionText,
    this.actionLeading,
    this.titleCase = .upper,
    this.titleMaxLines = 2,
    this.titleHeadingLevel = 2,
    this.announceOnShow = false,
  }) : assert(
         titleMaxLines == null || titleMaxLines > 0,
         'titleMaxLines must be positive',
       ),
       assert(
         (onActionPressed == null) == (actionText == null),
         'onActionPressed and actionText must be provided together',
       );

  @override
  Widget build(BuildContext context) {
    final subStyle = context.textStyles.bodyS(
      color: context.palette.text.darkerSub,
    );
    final hasGraphic = graphic != null || icon != null;

    final casedTitle = switch (titleCase) {
      .upper => title.upper,
      .lower => title.lower,
      .sentence => title.capitalise(true),
      .title => title.capitalise(),
      .none => title,
    };

    Widget view = Align(
      alignment: alignment,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        mainAxisAlignment: .center,
        children: [
          if (hasGraphic) ...[
            if (graphic != null)
              graphic!
            else
              GtImage(
                image: icon!,
                width: iconSize ?? 124,
                height: iconSize ?? 124,
                fit: .contain,
                alignment: .center,
                isDecorative: true,
              ),
            gapToTitle ?? const GtGap.yLg(),
          ],
          GtText(
            casedTitle,
            // Read in its own case; capitals can be spelt out.
            semanticsLabel: casedTitle == title ? null : title,
            headingLevel: titleHeadingLevel,
            style: titleStyle ?? context.textStyles.h6(),
            textAlign: .center,
            maxLines: titleMaxLines,
            overflow: .ellipsis,
          ),
          if (description != null) ...[
            gapToDescription ?? const GtGap.yMd(),
            GtRichText(
              description!,
              style: descriptionStyle ?? subStyle,
              textAlign: .center,
              maxLines: 5,
            ),
          ],
          if (onActionPressed != null) ...[
            gapToAction ?? const GtGap.yLg(),
            GtRaisedButton(
              onPressed: onActionPressed!,
              text: actionText ?? "",
              leading: actionLeading,
              variant: actionVariant ?? .primary,
              size: actionSize ?? .xsmall,
              alignment: actionAlignment,
            ),
          ],
        ],
      ),
    );

    if (announceOnShow) {
      view = GtAnnouncement(
        message: [title, ?_plain(description)].join('. '),
        child: view,
      );
    }

    return view;
  }
}

/// [markup] without the styling tags [GtRichText] reads, so a screen reader
/// does not speak them.
String? _plain(String? markup) {
  if (markup == null) return null;
  return markup
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}
