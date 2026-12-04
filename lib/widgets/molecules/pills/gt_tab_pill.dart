import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Defines the styling for a [GtTabPill], allowing for custom color
/// configurations for both active and inactive states.
class GtTabPillStyle {
  /// The text color for the pill when it is in an inactive state.
  final Color? textColor;

  /// The background color for the pill when it is in an inactive state.
  final Color? bgColor;

  /// The text color for the pill when it is in an active (selected) state.
  final Color? activeTextColor;

  /// The visual variant of the pill, which determines default color treatments.
  final GtPillVariant? variant;

  /// The background color for the pill when it is in an active (selected) state.
  final Color? activeBgColor;

  /// The text style for the pill, overriding the default text style.
  final TextStyle? textStyle;

  /// Creates a style configuration for a [GtTabPill].
  const GtTabPillStyle({
    this.variant,
    this.textColor,
    this.bgColor,
    this.activeTextColor,
    this.activeBgColor,
    this.textStyle,
  });
}

/// A specialized pill widget intended for tabbed selections.
///
/// Automatically toggles styles between selected and unselected states by comparing
/// the [value] against the [activeValue]. Triggers an automatic scroll into view when selected.
class GtTabPill<T> extends GtStatelessWidget {
  /// The unique underlying value represented by this tab pill.
  final T value;

  /// The currently active/selected value in the broader tab group.
  final T? activeValue;

  /// The primary tab text to display.
  final String text;

  /// The visual variant of the pill, which determines default color treatments.
  final GtPillVariant? variant;

  /// An optional leading icon to display alongside the text. Rendered at size 16.
  final IconData? icon;

  /// An optional trailing icon widget to display after the text. Rendered at size 16.
  final IconData? trailing;

  /// The alignment of the tab content within the pill wrapper.
  final Alignment? alignment;

  /// A callback triggered when the user taps to select the tab.
  final OnChanged<T> onSelect;

  /// The style configuration for this tab pill, allowing for custom color overrides.
  final GtTabPillStyle? style;

  /// Whether to scroll the pill into view when selected.
  final bool autoScroll;

  /// Whether this pill paints its own selected background.
  ///
  /// Tab bars with a shared sliding indicator disable this while preserving
  /// the selected text and semantics treatment.
  final bool showSelectedBackground;

  /// Whether the pill stretches to the width it is given, with its content
  /// centred, rather than hugging its content.
  ///
  /// Tab bars that split the row between their tabs set this.
  final bool fill;

  /// This tab's place in its bar, counted from 0, read with [tabCount] as
  /// "Tab 1 of 4" after the tab's name.
  ///
  /// Tab bars set both. Leave them null for a pill shown on its own.
  final int? tabIndex;

  /// How many tabs the bar holds. See [tabIndex].
  final int? tabCount;

  /// The name a screen reader announces for this tab, in the tab's own case.
  ///
  /// Read as [text] given, never upper-cased the way it is drawn, so a screen
  /// reader doesn't spell out a short word letter by letter.
  String semanticsName(BuildContext context) {
    if (tabIndex == null || tabCount == null) return text;
    return '$text\n${GtA11yStrings.tabPosition(context, tabIndex!, tabCount!)}';
  }

  /// Creates a [GtTabPill].
  const GtTabPill({
    super.key,
    required this.text,
    required this.value,
    required this.activeValue,
    required this.onSelect,
    this.variant,
    this.icon,
    this.trailing,
    this.alignment = .centerLeft,
    this.style,
    this.autoScroll = false,
    this.showSelectedBackground = true,
    this.fill = false,
    this.tabIndex,
    this.tabCount,
  });

  /// Creates a specialized selection variant of the tab pill.
  const factory GtTabPill.selection({
    Key? key,
    required String text,
    required T value,
    required T? activeValue,
    required OnChanged<T> onSelect,
    GtPillVariant? variant,
    IconData? icon,
    IconData? trailing,
    Alignment? alignment,
    GtTabPillStyle? style,
    bool autoScroll,
    bool showSelectedBackground,
    bool fill,
    int? tabIndex,
    int? tabCount,
  }) = GtSelectionPill<T>;

  /// The variant to draw: the [style]'s, else [variant], else
  /// [GtPillVariant.strong].
  GtPillVariant get effectiveVariant => style?.variant ?? variant ?? .strong;

  /// Gets the appropriate text color based on the tab's current selection state.
  Color getTextColor(GtPalette palette) {
    if (!isSelected) {
      return style?.textColor ?? effectiveVariant.getTextColor(palette);
    }
    final activeColor = switch (effectiveVariant) {
      .neutral => palette.text.darkerSub,
      _ => palette.text.white,
    };
    return style?.activeTextColor ?? activeColor;
  }

  /// Gets the appropriate background color based on the tab's current selection state.
  Color getBgColor(GtPalette palette) {
    if (isSelected && !showSelectedBackground) {
      return GtColors.transparent.value;
    }
    if (!isSelected) {
      return style?.bgColor ?? effectiveVariant.getBgColor(palette);
    }
    final activeColor = switch (effectiveVariant) {
      .primary => palette.primary.base,
      .neutral => palette.bg.sub,
      .featured => palette.feature.base,
      .info => palette.information.base,
      .success => palette.success.base,
      .warning => palette.warning.base,
      .error => palette.error.base,
      .highlighted => palette.highlighted.base,
      .stable => palette.stable.base,
      .verified => palette.success.base,
      .away => palette.away.base,
      _ => palette.bg.strong,
    };
    return style?.activeBgColor ?? activeColor;
  }

  /// Indicates whether this specific tab represents the active selected item.
  bool get isSelected => activeValue == value;

  @override
  Widget build(BuildContext context) {
    if (isSelected && autoScroll) context.scrollIntoView();
    final palette = context.palette;
    final textColor = getTextColor(palette);
    final bgColor = getBgColor(palette);
    final textStyle = style?.textStyle?.copyWith(color: textColor);
    Widget? iconWidget;
    Widget? trailingWidget;

    if (icon != null) {
      iconWidget = GtIcon.withColor(icon!, color: textColor, size: 16);
    }

    if (trailing != null) {
      trailingWidget = GtIcon.withColor(trailing!, color: textColor, size: 16);
    }

    return GtInkWell(
      borderRadius: context.borderRadiusSm,
      hapticFeedbackType: .selection,
      // A tab announced as a button loses its selected state, so the user has
      // no way to hear which one they are currently on.
      role: .tab,
      isSelected: isSelected,
      semanticsLabel: semanticsName(context),
      excludeDescendantSemantics: true,
      onTap: () => onSelect(value),
      child: GtPill(
        // A new pill when [fill] flips, because its container cannot animate
        // a minimum width between a finite value and infinity.
        key: ValueKey(fill),
        text: text.upper,
        bgColor: bgColor,
        constraints: BoxConstraints(
          minHeight: 32,
          minWidth: fill ? double.infinity : 0,
        ),
        borderStyle: .none,
        textStyle: textStyle ?? context.textStyles.buttonS(color: textColor),
        icon: iconWidget,
        padding: context.insets.symmetricDp(vertical: 8.px, horizontal: 12.px),
        trailing: trailingWidget,
        alignment: alignment,
        variant: effectiveVariant,
      ),
    );
  }
}

/// A specialized selection pill widget intended for inline selectable items.
///
/// Similar to [GtTabPill], but features distinct unselected styling with a completely
/// transparent background and modified typography treatments.
class GtSelectionPill<T> extends GtTabPill<T> {
  /// Creates a [GtSelectionPill].
  const GtSelectionPill({
    super.key,
    required super.text,
    required super.value,
    required super.activeValue,
    required super.onSelect,
    super.variant,
    super.icon,
    super.trailing,
    super.alignment = .centerLeft,
    super.style,
    super.autoScroll,
    super.showSelectedBackground,
    super.fill,
    super.tabIndex,
    super.tabCount,
  });

  @override
  Color getTextColor(GtPalette palette) {
    if (!isSelected) {
      return style?.textColor ?? palette.text.darkerSub;
    }
    final activeColor = super.getTextColor(palette);
    return style?.activeTextColor ?? activeColor;
  }

  @override
  Color getBgColor(GtPalette palette) {
    if (isSelected && !showSelectedBackground) {
      return GtColors.transparent.value;
    }
    if (!isSelected) {
      return style?.bgColor ?? GtColors.transparent.value;
    }
    final activeColor = super.getBgColor(palette);
    return style?.activeBgColor ?? activeColor;
  }

  @override
  Widget build(BuildContext context) {
    if (isSelected && autoScroll) context.scrollIntoView();
    final palette = context.palette;
    final textColor = getTextColor(palette);
    final bgColor = getBgColor(palette);
    final textStyle = style?.textStyle?.copyWith(color: textColor);
    Widget? iconWidget;
    Widget? trailingWidget;

    if (icon != null) {
      iconWidget = GtIcon.withColor(icon!, color: textColor, size: 16);
    }

    if (trailing != null) {
      trailingWidget = GtIcon.withColor(trailing!, color: textColor, size: 16);
    }

    return GtInkWell(
      borderRadius: context.borderRadiusMd,
      hapticFeedbackType: .selection,
      // A tab announced as a button loses its selected state, so the user has
      // no way to hear which one they are currently on.
      role: .tab,
      isSelected: isSelected,
      semanticsLabel: semanticsName(context),
      excludeDescendantSemantics: true,
      onTap: () => onSelect(value),
      child: GtPill(
        // See GtTabPill: the container cannot animate into an infinite width.
        key: ValueKey(fill),
        text: text.capitalise(),
        bgColor: bgColor,
        borderStyle: .none,
        borderRadius: context.borderRadiusMd,
        constraints: fill
            ? const BoxConstraints(minWidth: double.infinity)
            : null,
        textStyle:
            textStyle ??
            context.textStyles.labelS(color: textColor, weight: .w500),
        icon: iconWidget,
        padding: context.insets.symmetricDp(vertical: 4.px, horizontal: 12.px),
        trailing: trailingWidget,
        alignment: alignment,
        variant: effectiveVariant,
      ),
    );
  }
}
