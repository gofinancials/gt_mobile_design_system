import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A generic card widget that represents a selectable item within a group or list.
///
/// When [selected] is true, it displays a prominent border using the color
/// derived from the specified [variant]. It automatically scrolls into view
/// when tapped and triggers the [onSelect] callback with its assigned [value].
class GtSelectableCard<T> extends GtStatelessWidget {
  /// Overrides the selection border colour. It is painted only while [selected] is true.
  final Color? borderColor;

  /// Overrides background color. Null preserves the current default.
  final Color? backgroundColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Whether this card is currently selected.
  final bool selected;

  /// The callback triggered when the card is tapped. Passes the [value] associated with this card.
  final OnChanged<T> onSelect;

  /// The underlying data value associated with this card.
  final T value;

  /// The widget displayed inside the card.
  final Widget child;

  /// The visual variant determining the card's color scheme, particularly the border color when selected.
  ///
  /// Defaults to [GtCardVariant.featured].
  final GtCardVariant variant;

  /// The internal padding applied around the [child] to accommodate the selection border without clipping.
  final double selectedMargin;

  /// The border radius applied to the card's corners.
  ///
  /// If null, it defaults to the extra-large radius ([context.borderRadiusXl]).
  final BorderRadius? borderRadius;

  /// The name a screen reader announces for the card.
  ///
  /// Leave it null when [child] holds text that names the option. Supply it
  /// when [child] is only an image.
  final String? semanticsLabel;

  /// Creates a [GtSelectableCard].
  const GtSelectableCard({
    required this.selected,
    required this.onSelect,
    required this.value,
    required this.child,
    this.variant = .featured,
    this.selectedMargin = 0,
    this.borderRadius,
    super.key,
    this.borderColor,
    this.backgroundColor,
    this.padding,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selectedColor = variant.getIconColor(palette);

    BorderSide border = .none;
    if (selected) {
      border = BorderSide(color: borderColor ?? selectedColor, width: 2);
    }

    return GtCard(
      onPressed: () {
        onSelect(value);
        context.scrollIntoViewNow();
      },
      // One card is chosen from a set, as with radio buttons, so a screen
      // reader says which is selected rather than only "button".
      semanticRole: .radio,
      isChecked: selected,
      semanticsLabel: semanticsLabel,
      borderRadius: borderRadius ?? context.borderRadiusXl,
      padding: .zero,
      margin: .zero,
      border: border,
      color: backgroundColor ?? Colors.transparent,
      child: FittedBox(
        fit: .cover,
        child: Padding(padding: padding ?? .all(selectedMargin), child: child),
      ),
    );
  }
}

/// A specialized [GtSelectableCard] designed specifically for selecting user avatars.
///
/// It wraps a [GtImage] and applies specific border radii and dimensions suitable for avatars.
class GtAvatarSelectionCard extends GtStatelessWidget {
  /// Overrides the selection border colour. It is painted only while [selected] is true.
  final Color? borderColor;

  /// Overrides background color. Null preserves the current default.
  final Color? backgroundColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Whether this avatar is currently selected.
  final bool selected;

  /// The callback triggered when the avatar is tapped. Passes the [image] data.
  final OnChanged<AppImageData> onSelect;

  /// The image data representing the avatar.
  final AppImageData image;

  /// The border radius applied to the avatar image and its selection border.
  ///
  /// If null, it defaults to the medium radius ([context.borderRadiusMd]).
  final BorderRadius? borderRadius;

  /// The name a screen reader announces for the avatar option.
  ///
  /// Defaults to the [image]'s name.
  final String? semanticsLabel;

  /// Creates a [GtAvatarSelectionCard].
  const GtAvatarSelectionCard(
    this.image, {
    required this.selected,
    required this.onSelect,
    this.borderRadius,
    super.key,
    this.borderColor,
    this.backgroundColor,
    this.padding,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cornerRadius = borderRadius ?? context.borderRadiusMd;

    return GtSelectableCard(
      borderColor: borderColor,
      backgroundColor: backgroundColor,
      padding: padding,
      selectedMargin: 3,
      selected: selected,
      onSelect: onSelect,
      value: image,
      borderRadius: cornerRadius,
      semanticsLabel: semanticsLabel ?? image.name,
      child: ClipRRect(
        borderRadius: cornerRadius,
        child: GtImage(
          image: image,
          width: 80,
          height: 120,
          isDecorative: true,
        ),
      ),
    );
  }
}
