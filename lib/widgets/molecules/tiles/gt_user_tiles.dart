import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A specialized list tile for displaying account information, typically
/// showing an account name, subtitle, and an avatar or leading icon.
class GtAccountListTile extends GtStatelessWidget {
  /// The primary name or title of the account.
  final String title;

  /// Secondary information, typically the account type or currency.
  final String? subtitle;

  /// An icon or avatar displayed at the start of the tile.
  final Widget leading;

  /// An optional widget displayed at the end of the tile (e.g., balance, chevron, or switch).
  final Widget? trailing;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnPressed? onTap;

  /// Whether the [subtitle] should be rendered with a bolder text style. Defaults to true.
  final bool hasBoldSubtitle;

  /// Optional style override for the [title].
  final TextStyle? titleStyle;

  /// Optional style override for the [subtitle].
  final TextStyle? subtitleStyle;

  /// Optional vertical spacing override.
  final double? verticalSpacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Creates a [GtAccountListTile].
  const GtAccountListTile(
    this.title, {
    super.key,
    this.subtitle,
    required this.leading,
    this.trailing,
    this.onTap,
    this.hasBoldSubtitle = true,
    this.titleStyle,
    this.subtitleStyle,
    this.horizontalSpacing,
    this.verticalSpacing,
    this.padding,
  });

  /// Creates a skeleton of this tile, standing in for an account that is still
  /// loading.
  ///
  /// The tile is laid out with placeholder data under its own [GtSkeleton], so
  /// it shows only bones in the real tile's layout and announces nothing.
  /// Inside a [GtSkeletonList] or another skeleton it joins that skeleton's
  /// sweep.
  const factory GtAccountListTile.skeleton({Key? key}) =
      _GtAccountListTileSkeleton;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final defaultSubStyle = switch (hasBoldSubtitle) {
      true => context.textStyles.bodyXs(color: palette.text.sub, weight: .w500),
      _ => context.textStyles.bodyXs(color: palette.text.sub),
    };

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingMd,
          children: [
            leading,
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: verticalSpacing ?? 0,
                children: [
                  GtText(
                    title,
                    style:
                        titleStyle ?? context.textStyles.labelS(weight: .w600),
                  ),
                  if (subtitle.hasValue)
                    GtText(subtitle, style: subtitleStyle ?? defaultSubStyle),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// A list tile tailored for displaying contact information, showing a title,
/// subtitle, and a leading widget (usually an avatar).
class GtContactListTile extends GtStatelessWidget {
  /// The name or title of the contact.
  final String title;

  /// Secondary information, typically a username, email, or phone number.
  final String? subtitle;

  /// Optional style override for the [title].
  final TextStyle? titleStyle;

  /// Optional style override for the [subtitle].
  final TextStyle? subtitleStyle;

  /// An avatar or icon representing the contact.
  final Widget leading;

  /// An optional widget displayed at the end of the tile (e.g., balance, chevron, or switch).
  final Widget? trailing;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnPressed onTap;

  /// An optional spacing between the title amd subtitle.
  final double? spacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Creates a [GtContactListTile].
  const GtContactListTile(
    this.title, {
    super.key,
    required this.subtitle,
    required this.leading,
    required this.onTap,
    this.titleStyle,
    this.subtitleStyle,
    this.trailing,
    this.spacing,
    this.horizontalSpacing,
    this.padding,
  });

  /// Creates a skeleton of this tile, standing in for a contact that is still
  /// loading.
  ///
  /// The tile is laid out with placeholder data under its own [GtSkeleton], so
  /// it shows only bones in the real tile's layout and announces nothing.
  /// Inside a [GtSkeletonList] or another skeleton it joins that skeleton's
  /// sweep.
  const factory GtContactListTile.skeleton({Key? key}) =
      _GtContactListTileSkeleton;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final subStyle = context.textStyles.subHead2xs(color: palette.text.sub);
    final traillingWidget = GtIcon(
      GtIcons.chevronRight,
      size: 14,
      alignment: Alignment.centerRight,
      variant: .soft,
    );

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingBase,
          children: [
            leading,
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: spacing ?? 0,
                children: [
                  GtText(
                    title,
                    style:
                        titleStyle ?? context.textStyles.labelS(weight: .w600),
                  ),
                  if (subtitle.hasValue)
                    GtText(subtitle, style: subtitleStyle ?? subStyle),
                ],
              ),
            ),
            trailing ?? traillingWidget,
          ],
        ),
      ),
    );
  }
}

/// A list tile to display stakeholder information, generating a circular
/// avatar with initials based on the provided [name].
class GtStakeHolderListTile extends GtStatelessWidget {
  /// The full name of the stakeholder, used to generate the avatar initials.
  final String name;

  /// The stakeholder's role or position.
  final String position;

  /// Additional details about the stakeholder, such as ownership percentage.
  final String footer;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnPressed onTap;

  /// Optional vertical spacing override.
  final double? verticalSpacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Overrides name style. Null preserves the current default.
  final TextStyle? nameStyle;

  /// Overrides position style. Null preserves the current default.
  final TextStyle? positionStyle;

  /// Overrides footer style. Null preserves the current default.
  final TextStyle? footerStyle;

  /// Creates a [GtStakeHolderListTile].
  const GtStakeHolderListTile(
    this.name, {
    super.key,
    required this.position,
    required this.footer,
    required this.onTap,
    this.verticalSpacing,
    this.horizontalSpacing,
    this.padding,
    this.nameStyle,
    this.positionStyle,
    this.footerStyle,
  });

  /// The initials derived from [name] for the avatar, or an empty string if
  /// none can be derived.
  String get initials => AppHelpers.getInitials(name) ?? "";

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final leading = Row(
      crossAxisAlignment: .start,
      spacing: horizontalSpacing ?? context.spacingBase,
      children: [
        GtSquareConstrainedBox(
          context.dp(36.px),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: .circle,
              color: palette.primary.alpha10,
            ),
            child: Center(
              child: GtText(
                initials.upper,
                style: context.textStyles.avatar(
                  size: 16,
                  heightPx: 20,
                  weight: .w700,
                  color: palette.primary.base,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            spacing: verticalSpacing ?? context.spacingSm,
            mainAxisAlignment: .center,
            crossAxisAlignment: .stretch,
            children: [
              GtText(
                name.upper,
                semanticsLabel: name,
                style: nameStyle ?? context.textStyles.h7(),
              ),
              GtText(
                position,
                style:
                    positionStyle ??
                    context.textStyles.bodyS(color: palette.text.sub),
              ),
              GtText(
                footer,
                style:
                    footerStyle ??
                    context.textStyles.bodyXs(color: palette.primary.dark),
              ),
            ],
          ),
        ),
      ],
    );

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingBase,
          children: [
            Expanded(child: leading),
            GtIcon(GtIcons.chevronRight, size: 14, variant: .soft),
          ],
        ),
      ),
    );
  }
}

/// A list tile that displays a stakeholder's verification status, featuring
/// a trailing status widget.
class GtStakeHolderStatusListTile extends GtStatelessWidget {
  /// The full name of the stakeholder, used to generate the avatar initials.
  final String name;

  /// The stakeholder's role or position.
  final String position;

  /// A widget displayed at the end of the tile, typically a status pill.
  final Widget trailing;

  /// Whether the stakeholder's status is verified. If true, the tile is visually disabled.
  final bool isVerified;

  /// Optional vertical spacing override.
  final double? verticalSpacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Overrides name style. Null preserves the current default.
  final TextStyle? nameStyle;

  /// Overrides position style. Null preserves the current default.
  final TextStyle? positionStyle;

  /// Creates a [GtStakeHolderStatusListTile].
  const GtStakeHolderStatusListTile(
    this.name, {
    super.key,
    required this.position,
    required this.trailing,
    this.isVerified = false,
    this.verticalSpacing,
    this.horizontalSpacing,
    this.padding,
    this.nameStyle,
    this.positionStyle,
  });

  /// The initials derived from [name] for the avatar, or an empty string if
  /// none can be derived.
  String get initials => AppHelpers.getInitials(name) ?? "";

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GtDisabledOverlay(
      isVerified,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingBase,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints.tight(Size.square(36)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: .circle,
                  color: palette.primary.alpha10,
                ),
                child: Center(
                  child: GtText(
                    initials.upper,
                    style: context.textStyles.avatar(
                      size: 16,
                      heightPx: 20,
                      weight: .w700,
                      color: palette.primary.base,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                spacing: verticalSpacing ?? context.spacingSm,
                mainAxisAlignment: .center,
                crossAxisAlignment: .stretch,
                children: [
                  GtText(
                    name.upper,
                    semanticsLabel: name,
                    style: nameStyle ?? context.textStyles.h7(),
                  ),
                  GtText(
                    position,
                    style:
                        positionStyle ??
                        context.textStyles.bodyS(color: palette.text.sub),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// A list tile that displays an account type, featuring a trailing icon.
class GtAccountTypeListTile extends GtStatelessWidget {
  /// The title of the account type.
  final String title;

  /// The subtitle of the account type.
  final String subtitle;

  /// The icon of the account type.
  final IconData icon;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnPressed onTap;

  /// Optional vertical spacing override.
  final double? verticalSpacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Overrides title style. Null preserves the current default.
  final TextStyle? titleStyle;

  /// Overrides subtitle style. Null preserves the current default.
  final TextStyle? subtitleStyle;

  /// Creates a [GtAccountTypeListTile].
  const GtAccountTypeListTile(
    this.title, {
    super.key,
    required this.icon,
    required this.subtitle,
    required this.onTap,
    this.verticalSpacing,
    this.horizontalSpacing,
    this.padding,
    this.titleStyle,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final leading = Row(
      crossAxisAlignment: .start,
      spacing: horizontalSpacing ?? context.spacingMd,
      children: [
        Container(
          width: context.dp(36.px),
          height: context.dp(36.px),
          decoration: BoxDecoration(
            color: context.palette.bg.white,
            borderRadius: context.borderRadiusMd,
          ),
          child: Center(child: GtIcon(icon, size: context.dp(24.px))),
        ),
        Expanded(
          child: Column(
            mainAxisSize: .min,
            spacing: verticalSpacing ?? context.spacing.sm,
            crossAxisAlignment: .start,
            children: [
              GtText(
                title,
                style:
                    titleStyle ??
                    context.textStyles.subHead2M(
                      color: context.palette.text.strong,
                    ),
              ),
              GtText(
                subtitle,
                style:
                    subtitleStyle ??
                    context.textStyles.body2Xs(
                      color: palette.text.darkerSub,
                      heightPx: 16,
                    ),
              ),
            ],
          ),
        ),
      ],
    );

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: context.spacingBase,
          children: [
            Expanded(child: leading),
            GtIcon(GtIcons.chevronRight, size: 14, variant: .disabled),
          ],
        ),
      ),
    );
  }
}

/// Ignores a tap, for a skeleton tile that cannot be tapped.
void _ignoreTap() {}

/// A private skeleton of [GtAccountListTile], laid out with placeholder data under its
/// own [GtSkeleton].
class _GtAccountListTileSkeleton extends GtAccountListTile {
  /// Creates a [_GtAccountListTileSkeleton].
  const _GtAccountListTileSkeleton({super.key})
    : super(
        'Adaeze Okafor',
        subtitle: '0123456789',
        leading: const GtAvatar(initials: 'AO'),
      );

  @override
  Widget build(BuildContext context) {
    return GtSkeleton(
      child: Builder(builder: (context) => super.build(context)),
    );
  }
}

/// A private skeleton of [GtContactListTile], laid out with placeholder data under its
/// own [GtSkeleton].
class _GtContactListTileSkeleton extends GtContactListTile {
  /// Creates a [_GtContactListTileSkeleton].
  const _GtContactListTileSkeleton({super.key})
    : super(
        'Adaeze Okafor',
        subtitle: '0801 234 5678',
        leading: const GtAvatar(initials: 'AO'),
        onTap: _ignoreTap,
      );

  @override
  Widget build(BuildContext context) {
    return GtSkeleton(
      child: Builder(builder: (context) => super.build(context)),
    );
  }
}
