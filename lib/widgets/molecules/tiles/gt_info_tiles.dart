import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A list tile designed to display a descriptive label and its corresponding text value.
///
/// This widget is commonly used for summarizing form inputs, displaying read-only
/// account information, or presenting key-value pairs in a clean, vertical layout.
///
class GtInfoListTile extends GtStatelessWidget {
  /// The primary label or title for the information being displayed.
  final String label;

  /// The main text value or data associated with the [label].
  final String text;

  /// An optional widget, typically an icon, displayed at the start of the tile.
  final Widget? trailing;

  /// A callback triggered when the tile is tapped.
  ///
  /// If provided, the tile becomes interactive and provides haptic feedback.
  ///
  /// Null renders a static row with no [GtInkWell] and no semantic role, so
  /// an informational tile is not announced as a button. Matches
  /// [GtBaseListTileTemplate].
  final OnPressed? onTap;

  /// Optional custom [TextStyle] for the [text].
  ///
  /// If null, defaults to [GtTextStyles.subHead3M].
  final TextStyle? textStyle;

  /// Optional custom [TextStyle] for the [label].
  ///
  /// If null, defaults to [GtTextStyles.bodyXs] with a subtle color.
  final TextStyle? labelStyle;

  /// The gap between the [label] row and the [text] below it.
  ///
  /// Defaults to 8dp.
  final double? spacing;

  /// If true, [trailing] is centered against the [label] and [text] as a
  /// pair instead of sitting beside the [label] alone.
  ///
  /// Defaults to false.
  final bool centerTrailing;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Creates a [GtInfoListTile].
  const GtInfoListTile(
    this.label, {
    super.key,
    required this.text,
    this.trailing,
    this.labelStyle,
    this.textStyle,
    this.onTap,
    this.spacing,
    this.padding,
    this.centerTrailing = false,
  });

  /// Creates a skeleton of this tile, standing in for a detail that is still
  /// loading.
  ///
  /// The tile is laid out with placeholder data under its own [GtSkeleton], so
  /// it shows only bones in the real tile's layout and announces nothing.
  /// Inside a [GtSkeletonList] or another skeleton it joins that skeleton's
  /// sweep.
  const factory GtInfoListTile.skeleton({Key? key}) = _GtInfoListTileSkeleton;

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    final textColors = context.palette.text;
    final style = textStyle ?? styles.subHead3M(heightPx: 0);
    final hintStyle = labelStyle ?? styles.bodyS(color: textColors.sub);

    Widget labelChild = Row(
      crossAxisAlignment: .center,
      spacing: context.spacingSm,
      children: [
        Expanded(child: GtText(label, style: hintStyle)),
        ?trailing,
      ],
    );

    if (centerTrailing) {
      labelChild = GtText(label, style: hintStyle);
    }

    Widget child = Column(
      spacing: spacing ?? context.spacingSm,
      crossAxisAlignment: .stretch,
      children: [
        labelChild,
        GtText(text, style: style),
      ],
    );

    if (centerTrailing && trailing != null) {
      child = Row(
        crossAxisAlignment: .center,
        spacing: context.spacingSm,
        children: [
          Expanded(child: child),
          trailing!,
        ],
      );
    }

    child = Padding(
      padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
      child: child,
    );

    if (onTap != null) {
      return GtInkWell(
        role: .button,
        borderRadius: .zero,
        onTap: onTap,
        child: child,
      );
    }

    return child;
  }
}

/// A statistical list tile designed to prominently display a key metric or data point.
///
/// This widget is commonly used for dashboards and summary screens to highlight
/// key values (e.g., account balances, counts, percentages) along with an optional trend icon.
///
/// It can be rendered as a standalone tile or wrapped in a stylized card using
/// the [GtStatListTile.asCard] constructor.
class GtStatListTile extends GtStatelessWidget {
  /// Overrides background color. Null preserves the current default.
  final Color? backgroundColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Overrides title color. Null preserves the current default.
  final Color? titleColor;

  /// Overrides value color. Null preserves the current default.
  final Color? valueColor;

  /// Overrides vertical spacing in logical pixels. Null preserves the current default.
  final double? verticalSpacing;

  /// Overrides horizontal spacing in logical pixels. Null preserves the current default.
  final double? horizontalSpacing;

  /// The primary label or title for the information being displayed.
  final String title;

  /// The main text value or data associated with the [title].
  final String value;

  /// An optional widget, typically an icon, displayed alongside the title.
  final Widget? icon;

  /// A callback triggered when the tile is tapped.
  ///
  /// If provided, the tile becomes interactive and provides haptic feedback.
  final OnPressed? onTap;

  /// Optional custom [TextStyle] for the [value].
  ///
  /// If null, defaults to [GtTextStyles.h5].
  final TextStyle? valueStyle;

  /// Optional custom [TextStyle] for the [title].
  ///
  /// If null, defaults to [GtTextStyles.buttonXs] with a subtle color.
  final TextStyle? titleStyle;

  /// if true, the value will be displayed in green color, else in red color
  final bool isPositive;

  /// Internal flag to determine if the tile should be wrapped in a [GtCard].
  final bool _asCard;

  /// Creates a standard [GtStatListTile] without a card container.
  const GtStatListTile(
    this.title, {
    super.key,
    required this.value,
    this.icon,
    this.titleStyle,
    this.valueStyle,
    this.onTap,
    this.isPositive = true,
    this.backgroundColor,
    this.padding,
    this.titleColor,
    this.valueColor,
    this.verticalSpacing,
    this.horizontalSpacing,
  }) : _asCard = false;

  /// Creates a [GtStatListTile] that is automatically wrapped in a [GtCard].
  const GtStatListTile.asCard(
    this.title, {
    super.key,
    required this.value,
    this.icon,
    this.titleStyle,
    this.valueStyle,
    this.isPositive = true,
    this.onTap,
    this.backgroundColor,
    this.padding,
    this.titleColor,
    this.valueColor,
    this.verticalSpacing,
    this.horizontalSpacing,
  }) : _asCard = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final valueColor = isPositive ? palette.success.base : palette.error.base;
    final style = valueStyle ?? context.textStyles.h5(color: valueColor);
    final defaultTitleStyle = context.textStyles.buttonXs(
      color: palette.text.sub,
    );

    Widget child = Column(
      spacing: verticalSpacing ?? context.spacingBase,
      crossAxisAlignment: .start,
      children: [
        Row(
          spacing: horizontalSpacing ?? context.spacingSm,
          children: [
            ?icon,
            Expanded(
              child: GtText(
                title.upper,
                semanticsLabel: title,
                style: GtTextStyleOverrides.resolve(
                  titleStyle,
                  defaultTitleStyle,
                  titleColor,
                ),
              ),
            ),
          ],
        ),
        GtText(
          value,
          style: GtTextStyleOverrides.resolve(
            valueStyle,
            style,
            this.valueColor,
          ),
        ),
      ],
    );

    if (_asCard) {
      child = GtCard(
        color: backgroundColor,
        borderRadius: context.borderRadiusXl,

        padding: padding ?? context.insets.allDp(8.px),
        child: child,
      );
    }

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: child,
    );
  }
}

/// A list tile designed to display a descriptive label and its corresponding text value.
///
/// This widget is commonly used for summarizing form inputs, displaying read-only
/// account information, or presenting key-value pairs in a clean, vertical layout.
///
/// It can be rendered as a standalone tile or wrapped in a stylized card using
/// the [GtInputListTile.asCard] constructor.
class GtInputListTile extends GtStatelessWidget {
  /// Overrides background color. Null preserves the current default.
  final Color? backgroundColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Overrides label color. Null preserves the current default.
  final Color? labelColor;

  /// Overrides text color. Null preserves the current default.
  final Color? textColor;

  /// Overrides vertical spacing in logical pixels. Null preserves the current default.
  final double? verticalSpacing;

  /// Overrides horizontal spacing in logical pixels. Null preserves the current default.
  final double? horizontalSpacing;

  /// The primary label or title for the information being displayed.
  final String label;

  /// The main text value or data associated with the [label].
  final String text;

  /// An optional widget, typically an icon, displayed at the start of the tile.
  final Widget? leading;

  /// A callback triggered when the tile is tapped.
  ///
  /// If provided, the tile becomes interactive and provides haptic feedback.
  final OnPressed? onTap;

  /// Optional custom [TextStyle] for the [text].
  ///
  /// If null, defaults to [GtTextStyles.labelS] at weight 500, Figma Body/M.
  final TextStyle? textStyle;

  /// Optional custom [TextStyle] for the [label].
  ///
  /// If null, defaults to [GtTextStyles.bodyXs] with a subtle color.
  final TextStyle? labelStyle;

  /// Internal flag to determine if the tile should be wrapped in a [GtCard].
  final bool _asCard;

  /// Creates a standard [GtInputListTile] without a card container.
  const GtInputListTile(
    this.label, {
    super.key,
    required this.text,
    this.leading,
    this.labelStyle,
    this.textStyle,
    this.onTap,
    this.backgroundColor,
    this.padding,
    this.labelColor,
    this.textColor,
    this.verticalSpacing,
    this.horizontalSpacing,
  }) : _asCard = false;

  /// Creates a [GtInputListTile] that is automatically wrapped in a [GtCard].
  const GtInputListTile.asCard(
    this.label, {
    super.key,
    required this.text,
    this.leading,
    this.textStyle,
    this.labelStyle,
    this.onTap,
    this.backgroundColor,
    this.padding,
    this.labelColor,
    this.textColor,
    this.verticalSpacing,
    this.horizontalSpacing,
  }) : _asCard = true;

  @override
  Widget build(BuildContext context) {
    final style = textStyle ?? context.textStyles.labelS(weight: .w500);
    final hintStyle =
        (labelStyle ??
        context.textStyles.bodyXs(color: context.palette.text.sub));

    Widget child = Column(
      spacing: verticalSpacing ?? context.spacingSm,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GtText(
          label,
          style: GtTextStyleOverrides.resolve(
            labelStyle,
            hintStyle,
            labelColor,
          ),
        ),
        GtText(
          text,
          style: GtTextStyleOverrides.resolve(textStyle, style, textColor),
        ),
      ],
    );

    if (leading != null) {
      child = Row(
        spacing: horizontalSpacing ?? context.spacingBase,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints.tight(Size.square(20)),
            child: leading,
          ),
          Expanded(child: child),
        ],
      );
    }

    if (_asCard) {
      child = GtCard(
        color: backgroundColor,
        padding: padding,
        borderRadius: context.borderRadiusXl,
        child: child,
      );
    }

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: child,
    );
  }
}

/// A single-row tile that shows a label and its value side by side, and copies
/// the value to the clipboard when tapped.
///
/// The row reads, from start to end: the [leading] icon, the [label], the
/// [value] aligned to the end, and a copy icon. It suits IDs, account numbers,
/// or any short value the user might need to paste elsewhere.
///
/// The copy icon can be restyled with [copyIconVariant] and [copyIconSize].
/// For a layout that stacks the label above a subtitle, use
/// [GtStackedCopyTile].
class GtCopyTile extends GtStatelessWidget {
  /// The icon displayed at the start of the tile, typically representing the data type.
  final IconData leading;

  /// The descriptive label for the data (e.g., "Account Number").
  final String label;

  /// The text value displayed at the end of the row and copied to the
  /// clipboard when the tile is tapped.
  final String value;

  /// Overrides label style. Null preserves the current default.
  final TextStyle? labelStyle;

  /// Overrides value style. Null preserves the current default.
  final TextStyle? valueStyle;

  /// Overrides the color variant of the copy icon.
  ///
  /// Defaults to [GtIconVariant.strong].
  final GtIconVariant? copyIconVariant;

  /// Overrides the size of the copy icon in logical pixels.
  ///
  /// Defaults to 16.
  final double? copyIconSize;

  /// How the leading icon, the texts and the copy icon line up vertically.
  ///
  /// Defaults to [CrossAxisAlignment.center].
  final CrossAxisAlignment crossAxisAlignment;

  /// Additional accessibility guidance for the copy action.
  ///
  /// Defaults to "Copy", so a screen reader says what tapping the tile does.
  final String? semanticHint;

  /// Creates a [GtCopyTile] for easy data copying.
  const GtCopyTile(
    this.label, {
    super.key,
    required this.value,
    required this.leading,
    this.labelStyle,
    this.valueStyle,
    this.copyIconVariant,
    this.copyIconSize,
    this.crossAxisAlignment = .center,
    this.semanticHint,
  });

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    final textColors = context.palette.text;

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      semanticHint: semanticHint ?? GtA11yStrings.copy,
      onTap: () {
        context.copyText(value);
      },
      child: Row(
        spacing: context.spacingBase,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          GtIcon(leading, size: 20, alignment: Alignment.centerLeft),
          Expanded(
            child: GtText(
              label,
              textAlign: TextAlign.start,
              style:
                  labelStyle ??
                  styles.bodyXs(color: textColors.sub, weight: .w500),
            ),
          ),
          Expanded(
            child: GtText(
              value,
              textAlign: TextAlign.end,
              style: valueStyle ?? styles.bodyXs(weight: .w500),
            ),
          ),
          GtIcon(
            GtIcons.copyFilled,
            size: copyIconSize ?? 16,
            alignment: Alignment.centerRight,
            variant: copyIconVariant ?? .strong,
          ),
        ],
      ),
    );
  }
}

/// A tile that stacks a label above a subtitle and copies [value] to the
/// clipboard when tapped.
///
/// The text column sits between an optional [leading] widget and a copy icon
/// at the end. Passing a [trailing] widget replaces the copy icon. Tapping
/// anywhere on the tile still copies [value].
///
/// The tile shows [subtitle], not [value]. That lets it display a formatted or
/// masked version of the data while copying the raw value.
///
/// For a single-row label and value layout, use [GtCopyTile].
class GtStackedCopyTile extends GtStatelessWidget {
  /// An optional widget displayed at the start of the tile, such as an icon or
  /// avatar representing the data type.
  final Widget? leading;

  /// An optional widget displayed at the end of the tile in place of the
  /// default copy icon.
  ///
  /// When set, [copyIconVariant] and [copyIconSize] have no effect.
  final Widget? trailing;

  /// The descriptive label for the data (e.g., "Account Number").
  final String label;

  /// The text displayed beneath the [label], typically a readable form of
  /// [value].
  final String? subtitle;

  /// The text copied to the clipboard when the tile is tapped.
  ///
  /// It is not displayed. Show it, or a formatted version of it, through
  /// [subtitle].
  final String value;

  /// Overrides label style. Null preserves the current default.
  final TextStyle? labelStyle;

  /// Overrides subtitle style. Null preserves the current default.
  final TextStyle? subtitleStyle;

  /// Overrides the gap between the [label] and the [subtitle] in logical
  /// pixels. Null preserves the current default.
  final double? verticalSpacing;

  /// Overrides the gap between the [leading] widget, the text column and the
  /// copy icon or [trailing] widget in logical pixels. Null preserves the
  /// current default.
  final double? horizontalSpacing;

  /// The padding applied around the tile's content, inside the tap area.
  final EdgeInsetsGeometry? padding;

  /// Overrides the color variant of the default copy icon.
  ///
  /// Defaults to [GtIconVariant.disabled]. Ignored when [trailing] is set.
  final GtIconVariant? copyIconVariant;

  /// Overrides the size of the default copy icon in logical pixels.
  ///
  /// Defaults to 20dp. Ignored when [trailing] is set.
  final double? copyIconSize;

  /// How the [leading] widget, the text column and the copy icon or
  /// [trailing] widget line up vertically.
  ///
  /// Defaults to [CrossAxisAlignment.start].
  final CrossAxisAlignment rowCrossAxisAlignment;

  /// How the [label] and the [subtitle] line up horizontally within the text
  /// column.
  ///
  /// Defaults to [CrossAxisAlignment.start].
  final MainAxisAlignment columnMainAxisAlignment;

  /// Additional accessibility guidance for the copy action.
  ///
  /// Defaults to "Copy", so a screen reader says what tapping the tile does.
  final String? semanticHint;

  /// Creates a [GtStackedCopyTile] for easy data copying.
  const GtStackedCopyTile(
    this.label, {
    super.key,
    required this.value,
    this.leading,
    this.labelStyle,
    this.trailing,
    this.subtitle,
    this.subtitleStyle,
    this.verticalSpacing,
    this.horizontalSpacing,
    this.padding,
    this.copyIconVariant,
    this.copyIconSize,
    this.rowCrossAxisAlignment = .start,
    this.columnMainAxisAlignment = .start,
    this.semanticHint,
  });

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    final textColors = context.palette.text;
    final style = styles.bodyXs(color: textColors.sub, weight: .w500);
    final icon = GtIcon(
      GtIcons.copyFilled,
      size: copyIconSize ?? context.dp(20.px),
      alignment: Alignment.centerRight,
      variant: copyIconVariant ?? GtIconVariant.disabled,
    );

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      semanticHint: semanticHint ?? GtA11yStrings.copy,
      onTap: () {
        context.copyText(value);
      },
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingBase,
          crossAxisAlignment: rowCrossAxisAlignment,
          children: [
            ?leading,
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisAlignment: columnMainAxisAlignment,
                spacing: verticalSpacing ?? context.spacingSm,
                children: [
                  GtText(label, style: labelStyle ?? style),
                  GtText(
                    subtitle,
                    style: subtitleStyle ?? styles.labelS(weight: .w600),
                  ),
                ],
              ),
            ),
            trailing ?? icon,
          ],
        ),
      ),
    );
  }
}

/// A list tile used to present instructional or informative text alongside a prominent icon.
///
/// This widget is useful for onboarding steps, feature explanations, or any
/// scenario where text needs to be visually associated with a specific icon.
class GtInstructionListTile extends GtStatelessWidget {
  /// The instructional or informative text to display.
  final String text;

  /// The icon to display alongside the text.
  final IconData icon;

  /// The visual style variant for the [icon].
  ///
  /// Defaults to [GtIconVariant.soft].
  final GtIconVariant? iconVariant;

  /// Optional custom [TextStyle] for the [text].
  ///
  /// If null, defaults to [GtTextStyles.bodyXs].
  final TextStyle? textStyle;

  /// An optional callback triggered when the tile is tapped.
  ///
  /// Null renders a static row with no [GtInkWell] and no semantic role, so
  /// an instructional tile is not announced as a button. Matches
  /// [GtBaseListTileTemplate].
  final OnPressed? onTap;

  /// Optional custom size for the [icon].
  ///
  /// If null, defaults to 24px.
  final double? iconSize;

  /// How the icon and text should be aligned vertically.
  ///
  /// Defaults to [CrossAxisAlignment.start].
  final CrossAxisAlignment crossAxisAlignment;

  /// Overrides the gap between the [leading] widget, the text column and the
  /// copy icon or [trailing] widget in logical pixels. Null preserves the
  /// current default.
  final double? horizontalSpacing;

  /// Creates a [GtInstructionListTile] with the given [text] and [icon].
  const GtInstructionListTile(
    this.text, {
    super.key,
    required this.icon,
    this.onTap,
    this.iconVariant,
    this.textStyle,
    this.iconSize,
    this.horizontalSpacing,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      spacing: horizontalSpacing ?? context.spacingBase,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        GtIcon(
          icon,
          size: iconSize ?? context.dp(24.px),
          alignment: Alignment.topLeft,
          variant: iconVariant ?? GtIconVariant.soft,
        ),
        Expanded(
          child: GtText(text, style: textStyle ?? context.textStyles.bodyXs()),
        ),
      ],
    );

    if (onTap != null) {
      return GtInkWell(
        role: .button,
        borderRadius: .zero,
        onTap: onTap,
        child: child,
      );
    }

    return child;
  }
}

/// A list tile that displays a label and a value in a balanced two-column format.
///
/// The label is typically on the left, and the value (with optional prefix/suffix)
/// is on the right. This is often used in transaction details or summary screens.
class GtDoubleColumnListTile extends GtStatelessWidget {
  /// The text displayed in the left column, usually the field name.
  final String label;

  /// The text displayed in the right column, usually the field value.
  final String value;

  /// An optional widget displayed immediately before the [value].
  final Widget? valuePrefix;

  /// An optional widget displayed immediately after the [value].
  final Widget? valueSuffix;

  /// An optional widget displayed immediately after the [label], such as an
  /// info icon.
  ///
  /// The label shrinks to make room for it, so a long label is ellipsised
  /// rather than pushing the suffix out of view.
  final Widget? labelSuffix;

  /// The gap between the [value] and its [valuePrefix] or [valueSuffix].
  ///
  /// Defaults to 8dp.
  final double? valueSpacing;

  ///Maximum number of lines for the label.
  final int labelMaxLines;

  /// Maximum number of lines for the value. Defaults to 2.
  ///
  /// Null lets the value wrap over as many lines as it needs, for a value
  /// that must be read in full, such as a charge the customer agrees to pay.
  /// [valueMiddleEllipsis] keeps a null value to one line, so a value meant to
  /// wrap leaves it off.
  final int? valueMaxLines;

  /// How a [value] longer than [valueMaxLines] ends. Defaults to
  /// [TextOverflow.ellipsis].
  ///
  /// Ignored when [valueMiddleEllipsis] is set, which always shortens from the
  /// middle; leave that off for any other overflow to apply. Also ignored
  /// when [valueMaxLines] is null, since a value with no cap never overflows.
  final TextOverflow valueOverflow;

  /// Whether to emphasize the [value] text over the [label].
  ///
  /// If true (default), the value uses a stronger style while the label is subtler.
  final bool highlightValue;

  /// Optional custom [TextStyle] for the [value].
  final TextStyle? valueTextStyle;

  /// Optional custom [TextStyle] for the [label].
  final TextStyle? labelTextStyle;

  /// The padding applied around the tile's content.
  ///
  /// Null preserves the current default of no padding.
  final EdgeInsetsGeometry? padding;

  /// If true, the [label] column expands to fill the available space and the
  /// value column sizes to its own content, instead of splitting the row at
  /// a fixed 4:5 ratio.
  ///
  /// Because the value column is no longer width-constrained, [valueMaxLines]
  /// and its ellipsis stop applying: use this only where the value is known
  /// to stay short.
  ///
  /// Defaults to false.
  final bool fitColumnsToContent;

  /// Whether a [value] too long for its column is shortened from the middle,
  /// keeping its head and tail, rather than from the end. Defaults to false.
  ///
  /// Set it for values whose end carries their meaning, such as an account
  /// number or an IBAN. See [GtText.middleEllipsis]. Like the end ellipsis,
  /// it has no effect under [fitColumnsToContent], where the value column is
  /// not width-constrained.
  final bool valueMiddleEllipsis;

  /// Creates a [GtDoubleColumnListTile].
  const GtDoubleColumnListTile(
    this.label, {
    super.key,
    required this.value,
    this.valuePrefix,
    this.valueSuffix,
    this.labelSuffix,
    this.valueSpacing,
    this.labelMaxLines = 1,
    this.valueMaxLines = 2,
    this.highlightValue = true,
    this.valueTextStyle,
    this.labelTextStyle,
    this.padding,
    this.fitColumnsToContent = false,
    this.valueMiddleEllipsis = false,
    this.valueOverflow = .ellipsis,
  }) : assert(
         highlightValue || (valueTextStyle == null && labelTextStyle == null),
         'valueTextStyle and labelTextStyle must be null if highlightValue is false',
       );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette.text;
    final textStyles = context.textStyles;
    TextStyle labelStyle =
        labelTextStyle ?? textStyles.bodyXs(color: palette.sub, weight: .w500);
    TextStyle valueStyle = valueTextStyle ?? textStyles.bodyXs(weight: .w500);

    if (!highlightValue) {
      labelStyle = labelStyle.copyWith(color: palette.strong);
      valueStyle = valueStyle.copyWith(color: palette.soft);
    }

    // The label and value are read together, as one stop, through the
    // Semantics wrapping the row below.
    Widget labelChild = ExcludeSemantics(
      child: GtText(
        label,
        style: labelStyle,
        maxLines: labelMaxLines,
        overflow: .ellipsis,
      ),
    );

    if (labelSuffix != null) {
      labelChild = Row(
        spacing: context.spacingSm,
        children: [
          Flexible(child: labelChild),
          _ownNode(labelSuffix!),
        ],
      );
    }

    // An ellipsis drops every line after the first that overflows, even with
    // no cap on the lines, so a value that wraps without one is clipped
    // instead, which a wrapping value never needs. Leaving it null would let
    // an ambient DefaultTextStyle bring an ellipsis back.
    TextOverflow overflow = valueOverflow;
    if (valueMaxLines == null) overflow = .clip;

    final valueChild = Row(
      mainAxisAlignment: .end,
      mainAxisSize: .min,
      spacing: valueSpacing ?? context.spacingBase,
      children: [
        if (valuePrefix case final prefix?) _ownNode(prefix),
        Flexible(
          child: ExcludeSemantics(
            child: GtText(
              value,
              style: valueStyle,
              textAlign: TextAlign.end,
              overflow: overflow,
              maxLines: valueMaxLines,
              middleEllipsis: valueMiddleEllipsis,
            ),
          ),
        ),
        if (valueSuffix case final suffix?) _ownNode(suffix),
      ],
    );

    Widget row = Row(
      spacing: context.spacingMd,
      children: [
        Expanded(flex: 4, child: labelChild),
        Expanded(flex: 5, child: valueChild),
      ],
    );

    if (fitColumnsToContent) {
      row = Row(
        spacing: context.spacingMd,
        children: [
          Expanded(child: labelChild),
          valueChild,
        ],
      );
    }

    if (padding != null) {
      row = Padding(padding: padding!, child: row);
    }

    // One stop reading "Reference, TRX24" rather than two. Not a container,
    // so inside a tappable row the reading lands on the row's own button.
    return Semantics(label: label, value: value, child: row);
  }

  /// Keeps [child], such as an info button beside the label, a stop of its
  /// own rather than merged into the row's reading.
  static Widget _ownNode(Widget child) {
    return Semantics(container: true, child: child);
  }
}

/// A minimalistic tile for displaying a small leading widget alongside a text label.
///
/// This is typically used for subtle inline information, such as help hints,
/// status indicators, or small informational notes within a larger context.
class GtSimpleInfoTile extends GtStatelessWidget {
  /// Overrides style. Null preserves the current default.
  final TextStyle? style;

  /// Overrides text color. Null preserves the current default.
  final Color? textColor;

  /// Overrides horizontal spacing in logical pixels. Null preserves the current default.
  final double? horizontalSpacing;

  /// The widget to display at the start, such as a small status icon.
  final Widget leading;

  /// The informational text content.
  final String text;

  /// Creates a [GtSimpleInfoTile].
  const GtSimpleInfoTile({
    super.key,
    required this.leading,
    required this.text,
    this.style,
    this.textColor,
    this.horizontalSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: horizontalSpacing ?? context.spacingSm,
      mainAxisSize: .min,
      children: [
        GtSquareConstrainedBox(16, child: leading),
        FractionalTranslation(
          translation: Offset(0, .1),
          child: GtText(
            text,
            style: GtTextStyleOverrides.resolve(
              style,
              context.textStyles.bodyXs(color: context.palette.text.sub),
              textColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// A list tile designed to display a service or bank name alongside its operational success rate percentage pill.
///
/// Dynamically formats the [successRate] percentage (0.0 to 1.0) and applies semantic color
/// variants (stable for >= 90%, away for >= 80%, warning for >= 70%, and error below 70%).
///
/// A null [successRate] draws a neutral pill reading [unavailableText], so an
/// institution with no known rate keeps its row. While [isLoading] is set the
/// pill is drawn as a skeleton and the [leading] and [text] stay real.
///
/// {@category molecules}
/// {@category tiles}
class GtSuccessRateTile extends GtStatelessWidget {
  /// Overrides text style. Null preserves the current default.
  final TextStyle? textStyle;

  /// Overrides text color. Null preserves the current default.
  final Color? textColor;

  /// Overrides horizontal spacing in logical pixels. Null preserves the current default.
  final double? horizontalSpacing;

  /// Overrides percentage padding. Null preserves the current default.
  final EdgeInsetsGeometry? percentagePadding;

  /// Overrides percentage style. Null preserves the current default.
  final TextStyle? percentageStyle;

  /// Overrides percentage color. Null preserves the current default.
  final Color? percentageColor;

  /// Overrides percentage background color. Null preserves the current default.
  final Color? percentageBackgroundColor;

  /// The widget to display at the start, such as an institution logo or avatar.
  final Widget leading;

  /// The informational text content, typically the bank or service name.
  final String text;

  /// The success rate of the transaction as a decimal between 0.0 and 1.0, or
  /// null when no rate is available.
  final double? successRate;

  /// The label of the pill when [successRate] is null.
  ///
  /// If null, defaults to localized `"notAvailable"`.
  final String? unavailableText;

  /// Whether the rate is still being fetched, drawing the pill as a skeleton.
  /// Defaults to false.
  final bool isLoading;

  /// What is announced while [isLoading] is set, such as "Loading rate".
  ///
  /// See [GtSkeleton.semanticsLabel].
  final String? loadingSemanticsLabel;

  /// Opens more about this bank's rate. When set, the row ends in an 18
  /// chevron in the soft stroke and the whole row is the tap target
  /// (Benchmarking `133:5865`).
  final OnPressed? onTap;

  /// Creates a [GtSuccessRateTile].
  const GtSuccessRateTile({
    super.key,
    required this.leading,
    required this.text,
    this.successRate,
    this.unavailableText,
    this.isLoading = false,
    this.loadingSemanticsLabel,
    this.onTap,
    this.textStyle,
    this.textColor,
    this.horizontalSpacing,
    this.percentagePadding,
    this.percentageStyle,
    this.percentageColor,
    this.percentageBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.textStyles;

    GtPillVariant variant = switch (successRate) {
      null => .neutral,
      >= .9 => .stable,
      >= .8 => .away,
      >= .7 => .warning,
      _ => .error,
    };
    final label = switch (successRate) {
      double rate => "${(100 * rate.clamp(0, 1)).round()}%",
      null => unavailableText ?? "notAvailable".utr(),
    };
    final textColor = switch (variant) {
      .neutral => palette.text.sub,
      .stable => palette.stable.dark,
      .away => palette.away.dark,
      .warning => palette.warning.dark,
      _ => palette.error.dark,
    };

    Widget pill = GtPill(
      text: label,
      variant: variant,
      bgColor: percentageBackgroundColor ?? variant.getBgColor(context.palette),
      textColor: percentageColor ?? textColor,
      textStyle: GtTextStyleOverrides.resolve(
        percentageStyle,
        style.ratePill(color: textColor),
        percentageColor,
      ),
      borderRadius: context.borderRadius4Xl,
      padding:
          percentagePadding?.resolve(Directionality.of(context)) ??
          context.insets.symmetricDp(vertical: 4.px, horizontal: 8.px),
      alignment: .centerRight,
    );
    if (isLoading) {
      pill = GtSkeleton(semanticsLabel: loadingSemanticsLabel, child: pill);
    }

    final row = Row(
      spacing: horizontalSpacing ?? context.spacingBase,
      children: [
        leading,
        Expanded(
          child: GtText(
            text,
            style: GtTextStyleOverrides.resolve(
              textStyle,
              style.labelS(weight: .w600),
              this.textColor,
            ),
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ),
        pill,
        if (onTap != null)
          GtIcon(
            GtIcons.chevronRightOutline,
            size: context.dp(18.px),
            variant: .soft,
          ),
      ],
    );
    if (onTap == null) return row;
    return GtInkWell(role: .button, onTap: onTap, child: row);
  }
}

/// A private skeleton of [GtInfoListTile], laid out with placeholder data under its
/// own [GtSkeleton].
class _GtInfoListTileSkeleton extends GtInfoListTile {
  /// Creates a [_GtInfoListTileSkeleton].
  const _GtInfoListTileSkeleton({super.key})
    : super('Account name', text: 'Adaeze Okafor');

  @override
  Widget build(BuildContext context) {
    return GtSkeleton(
      child: Builder(builder: (context) => super.build(context)),
    );
  }
}
