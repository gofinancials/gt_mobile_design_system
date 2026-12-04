import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A generic list tile used for rendering items in a menu or dropdown.
///
/// Returns a strongly-typed [value] via the [onSelect] callback when tapped.
class GtMenuListTile<T> extends StatelessWidget {
  /// The primary text to display in the menu tile.
  final String text;

  /// The icon to display at the end of the menu tile.
  final IconData icon;

  /// The value to return when this menu item is selected.
  final T value;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnChanged<T> onSelect;

  /// Overrides title style. Null preserves the current default.
  final TextStyle? titleStyle;

  /// Creates a [GtMenuListTile].
  const GtMenuListTile(
    this.text, {
    super.key,
    required this.icon,
    required this.value,
    required this.onSelect,
    this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return GtInkWell(
      borderRadius: .zero,
      hapticFeedbackType: .selection,
      // A menu row performs an action rather than selecting one of a set.
      role: .button,
      semanticsLabel: text,
      // The label names the row, so the visible text is not read again.
      excludeDescendantSemantics: true,
      onTap: () => onSelect(value),
      child: Padding(
        padding: context.insets.symmetricDp(vertical: 4.px),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: GtText(
                text,
                style: titleStyle ?? context.textStyles.labelS(weight: .w600),
              ),
            ),
            GtIcon.withColor(
              icon,
              size: 20,
              color: context.palette.primary.dark,
            ),
          ],
        ),
      ),
    );
  }
}

/// A generic list tile used for selection from a list of options.
///
/// Displays a prominent checkmark when [isSelected] is true.
class GtSelectionListTile<T> extends GtStatelessWidget {
  /// The value represented by this selection tile.
  final T value;

  /// The primary text or label to display.
  final String text;

  /// An optional widget, typically an icon or avatar, to display at the start of the tile.
  final Widget? leading;

  /// Whether this tile is currently selected, which controls the visibility of the checkmark.
  final bool isSelected;

  /// The callback triggered when the tile is tapped.
  final OnChanged<T> onSelect;

  /// Overrides title style. Null preserves the current default.
  final TextStyle? titleStyle;

  /// The color of the tick on the selected tile. Defaults to the palette's
  /// success color.
  ///
  /// Pass the palette's primary color, for example, to match a design that
  /// draws the tick in the brand color.
  final Color? tickColor;

  /// The size of the tick on the selected tile. Defaults to 28 on this tile
  /// and 24 on [GtSelectionColumnListTile].
  final double? tickSize;

  /// Creates a standard [GtSelectionListTile].
  const GtSelectionListTile(
    this.text, {
    super.key,
    required this.value,
    required this.isSelected,
    required this.onSelect,
    this.leading,
    this.titleStyle,
    this.tickColor,
    this.tickSize,
  });

  /// Creates a skeleton of this tile, standing in for an option that is still
  /// loading.
  ///
  /// The tile is laid out with placeholder data under its own [GtSkeleton], so
  /// it shows only bones in the real tile's layout and announces nothing.
  /// Inside a [GtSkeletonList] or another skeleton it joins that skeleton's
  /// sweep.
  ///
  /// [value] is any placeholder of the list's type; it is never selected or
  /// reported.
  const factory GtSelectionListTile.skeleton({Key? key, required T value}) =
      _GtSelectionListTileSkeleton<T>;

  /// Creates a [GtSelectionColumnListTile] that displays a secondary [description]
  /// below the primary text.
  const factory GtSelectionListTile.withDescription(
    String text, {
    Key? key,
    required T value,
    required bool isSelected,
    required OnChanged<T> onSelect,
    required String description,
    Widget? leading,
    TextStyle? titleStyle,
    TextStyle? descriptionStyle,
    Color? tickColor,
    double? tickSize,
  }) = GtSelectionColumnListTile;

  /// Creates a [GtRoleSelectionListTile] specifically designed for assigning
  /// roles or permissions, featuring a checkbox and an optional footer.
  const factory GtSelectionListTile.forRole(
    String text, {
    Key? key,
    required T value,
    required bool isSelected,
    required OnChanged<T> onSelect,
    required String description,
    Widget? footer,
    bool? asCard,
    Color? backgroundColor,
    EdgeInsetsGeometry? padding,
    TextStyle? titleStyle,
    Color? titleColor,
    TextStyle? descriptionStyle,
    Color? descriptionColor,
    double? horizontalSpacing,
    double? verticalSpacing,
    double? footerSpacing,
  }) = GtRoleSelectionListTile;

  @override
  Widget build(BuildContext context) {
    final textStyles = context.textStyles;
    TextStyle labelStyle = textStyles.bodyM();

    return GtInkWell(
      borderRadius: .zero,
      hapticFeedbackType: .selection,
      role: .radio,
      isChecked: isSelected,
      semanticsLabel: text,
      // The label names the row, so the visible text is not read again.
      excludeDescendantSemantics: true,
      onTap: () => onSelect(value),
      child: Row(
        spacing: context.spacingMd,
        children: [
          if (leading != null) GtSquareConstrainedBox(30, child: leading),
          Expanded(child: GtText(text, style: titleStyle ?? labelStyle)),
          GtSquareConstrainedBox(
            30,
            child: Visibility(
              visible: isSelected,
              maintainAnimation: true,
              maintainSize: true,
              maintainState: true,
              child: _GtSelectionTick(color: tickColor, size: tickSize ?? 28),
            ),
          ),
        ],
      ),
    );
  }
}

/// A variant of [GtSelectionListTile] that displays a description below the
/// primary text, formatted in a column.
class GtSelectionColumnListTile<T> extends GtSelectionListTile<T> {
  /// The secondary text providing more details about the selection option.
  final String description;

  /// Overrides description style. Null preserves the current default.
  final TextStyle? descriptionStyle;

  /// Creates a [GtSelectionColumnListTile].
  const GtSelectionColumnListTile(
    super.text, {
    super.key,
    required super.value,
    required super.isSelected,
    required super.onSelect,
    required this.description,
    super.leading,
    super.titleStyle,
    this.descriptionStyle,
    super.tickColor,
    super.tickSize,
  });

  @override
  Widget build(BuildContext context) {
    final textStyles = context.textStyles;
    TextStyle textStyle = textStyles.h7();
    TextStyle descriptionStyle = textStyles.labelS(
      color: context.palette.text.sub,
      weight: .w500,
    );

    Widget child = Row(
      spacing: context.spacingMd,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: context.spacingBase,
            children: [
              GtText(text, style: titleStyle ?? textStyle),
              GtText(
                description,
                style: this.descriptionStyle ?? descriptionStyle,
              ),
            ],
          ),
        ),
        GtSquareConstrainedBox(
          30,
          child: Visibility(
            visible: isSelected,
            maintainAnimation: true,
            maintainSize: true,
            maintainState: true,
            child: _GtSelectionTick(color: tickColor, size: tickSize ?? 24),
          ),
        ),
      ],
    );

    if (leading != null) {
      child = Row(
        spacing: context.spacingMd,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GtSquareConstrainedBox(30, child: leading),
          Expanded(child: child),
        ],
      );
    }

    return GtInkWell(
      borderRadius: .zero,
      hapticFeedbackType: .selection,
      role: .radio,
      isChecked: isSelected,
      onTap: () => onSelect(value),
      child: child,
    );
  }
}

/// A selection tile styled specifically for assigning roles or permissions.
///
/// Incorporates a leading checkbox and an optional footer widget.
class GtRoleSelectionListTile<T> extends GtSelectionListTile<T> {
  /// Overrides background color. Null preserves the current default.
  final Color? backgroundColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Overrides title color. Null preserves the current default.
  final Color? titleColor;

  /// Overrides description style. Null preserves the current default.
  final TextStyle? descriptionStyle;

  /// Overrides description color. Null preserves the current default.
  final Color? descriptionColor;

  /// Overrides horizontal spacing in logical pixels. Null preserves the current default.
  final double? horizontalSpacing;

  /// Overrides vertical spacing in logical pixels. Null preserves the current default.
  final double? verticalSpacing;

  /// Overrides footer spacing in logical pixels. Null preserves the current default.
  final double? footerSpacing;

  /// An optional widget to display at the bottom of the tile.
  final Widget? footer;

  /// The secondary text explaining the role or permission in detail.
  final String description;

  /// Internal flag to determine if the tile should be wrapped in a [GtCard].
  final bool _asCard;

  /// Creates a [GtRoleSelectionListTile].
  const GtRoleSelectionListTile(
    super.text, {
    super.key,
    required super.value,
    required super.isSelected,
    required super.onSelect,
    required this.description,
    this.footer,
    bool? asCard,
    this.backgroundColor,
    this.padding,
    super.titleStyle,
    this.titleColor,
    this.descriptionStyle,
    this.descriptionColor,
    this.horizontalSpacing,
    this.verticalSpacing,
    this.footerSpacing,
  }) : _asCard = asCard ?? false;

  @override
  Widget build(BuildContext context) {
    final textStyles = context.textStyles;
    TextStyle textStyle = textStyles.labelM(weight: .w600);
    TextStyle descriptionStyle = textStyles.bodyS(
      color: context.palette.text.sub,
    );

    Widget child = Row(
      spacing: horizontalSpacing ?? context.spacingMd,
      crossAxisAlignment: .start,
      children: [
        GtCheckBox(
          value: value,
          onChanged: onSelect,
          isActive: isSelected,
          activeColor: context.palette.staticColors.black,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: verticalSpacing ?? context.spacingSm,
            children: [
              GtText(
                text,
                style: GtTextStyleOverrides.resolve(
                  titleStyle,
                  textStyle,
                  titleColor,
                ),
              ),
              GtText(
                description,
                style: GtTextStyleOverrides.resolve(
                  this.descriptionStyle,
                  descriptionStyle,
                  descriptionColor,
                ),
              ),
              if (footer != null) ...[
                (footerSpacing == null
                    ? const GtGap.yBase()
                    : SizedBox(height: footerSpacing)),
                ?footer,
              ],
            ],
          ),
        ),
      ],
    );

    if (_asCard) {
      child = GtCard(
        color: backgroundColor,
        padding: padding ?? context.insets.allDp(12.px),
        borderRadius: 8.circularBorderRadius,
        child: child,
      );
    }

    return GtInkWell(
      borderRadius: .zero,
      hapticFeedbackType: .selection,
      role: .radio,
      isChecked: isSelected,
      onTap: () => onSelect(value),
      child: child,
    );
  }
}

/// A specialized selection tile for choosing countries.
///
/// Displays the country's flag and name, along with a checkmark if selected.
class GtCountrySelectionListTile extends GtStatelessWidget {
  /// The country data represented by this tile.
  final Country value;

  /// Whether to display the country code before the country name.
  final bool showCountryCode;

  /// Whether this country is currently selected.
  final bool isSelected;

  /// The callback triggered when the tile is tapped.
  final OnChanged<Country> onSelect;

  /// Overrides text style. Null preserves the current default.
  final TextStyle? textStyle;

  /// Creates a [GtCountrySelectionListTile].
  const GtCountrySelectionListTile(
    this.value, {
    super.key,
    this.showCountryCode = false,
    required this.isSelected,
    required this.onSelect,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final style =
        textStyle ?? context.textStyles.bodyS(color: context.palette.text.soft);
    final size = context.dp(34.px);

    Widget name = Text.rich(
      TextSpan(
        children: [
          if (showCountryCode)
            TextSpan(text: "${value.countryCode} ", style: style),
          TextSpan(text: value.displayName.capitalise(), style: style),
        ],
      ),
    );

    if (context.inSkeleton) {
      name = GtBone(child: name);
    }

    return GtInkWell(
      borderRadius: .zero,
      hapticFeedbackType: .selection,
      role: .radio,
      isChecked: isSelected,
      onTap: () => onSelect(value),
      child: Row(
        spacing: context.spacingBase,
        children: [
          GtSvg(
            value.circleSvgFlagUrl,
            fit: .cover,
            width: size,
            height: size,
            isDecorative: true,
          ),
          Expanded(child: name),
          if (isSelected)
            GtIcon(GtIcons.checkSolid, alignment: Alignment.centerRight),
        ],
      ),
    );
  }
}

/// A private tick marking the selected [GtSelectionListTile] or
/// [GtSelectionColumnListTile].
class _GtSelectionTick extends GtStatelessWidget {
  /// The color of the tick, or null for the palette's success color.
  final Color? color;

  /// The size of the tick.
  final double size;

  /// Creates a [_GtSelectionTick].
  const _GtSelectionTick({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return GtIcon.withColor(
      GtIcons.checkSolid,
      color: color ?? context.palette.success.base,
      size: size,
      alignment: Alignment.centerRight,
    );
  }
}

/// Ignores a selection, for a skeleton tile that cannot be selected.
void _ignoreSelection(Object? _) {}

/// A private skeleton of [GtSelectionListTile<T>], laid out with placeholder data under its
/// own [GtSkeleton].
class _GtSelectionListTileSkeleton<T> extends GtSelectionListTile<T> {
  /// Creates a [_GtSelectionListTileSkeleton].
  const _GtSelectionListTileSkeleton({super.key, required super.value})
    : super('Savings account', isSelected: false, onSelect: _ignoreSelection);

  @override
  Widget build(BuildContext context) {
    return GtSkeleton(
      child: Builder(builder: (context) => super.build(context)),
    );
  }
}
