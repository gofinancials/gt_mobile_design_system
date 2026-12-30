import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A specialized app bar for the home screen featuring a user avatar and quick action icons.
class GtProAppBar extends GtStatelessWidget implements PreferredSizeWidget {
  /// Optional avatar image data for the current user.
  final AppImageData? avatar;

  /// The full name of the user, used to generate initials if [avatar] is absent.
  final String fullName;

  /// The name of the users business.
  final String businessName;

  /// Callback triggered when the hide/visibility icon is pressed.
  final OnPressed onClickStat;

  /// Callback triggered when the profile detail is pressed.
  final OnPressed onClickProfile;

  /// Callback triggered when the notification icon is pressed.
  final OnPressed onClickNotification;

  /// Flags the business as verified or not to show the verified badge
  final bool verified;

  /// The name a screen reader announces for the statistics button.
  ///
  /// Defaults to [GtA11yStrings.statistics], "Statistics".
  final String? statSemanticsLabel;

  /// The name a screen reader announces for the avatar, which opens the
  /// profile.
  ///
  /// Defaults to [GtA11yStrings.profile], "Profile".
  final String? profileSemanticsLabel;

  /// The name a screen reader announces for the notifications button.
  ///
  /// Defaults to [GtA11yStrings.notifications], "Notifications".
  final String? notificationSemanticsLabel;

  /// The word a screen reader reads for the verified badge.
  ///
  /// Defaults to [GtA11yStrings.verified], "Verified".
  final String? verifiedSemanticsLabel;

  /// Creates a [GtProAppBar].
  const GtProAppBar({
    this.avatar,
    required this.onClickStat,
    required this.onClickProfile,
    required this.onClickNotification,
    required this.fullName,
    required this.businessName,
    this.verified = false,
    this.statSemanticsLabel,
    this.profileSemanticsLabel,
    this.notificationSemanticsLabel,
    this.verifiedSemanticsLabel,
    super.key,
  });

  /// The first word of [fullName], or [GtA11yStrings.user] when there is
  /// none, which a host app translates under `a11yUser`.
  String get _firstName {
    if (!fullName.hasValue) return GtA11yStrings.user;
    final names = fullName.split(" ");
    return names.first.hasValue ? names.first : GtA11yStrings.user;
  }

  @override
  Widget build(BuildContext context) {
    final toolbarHeight = MediaQuery.paddingOf(context).top;
    final btnColor = Colors.transparent;

    Widget business = Text.rich(
      TextSpan(
        text: businessName.capitalise(),
        children: [
          if (verified) ...[
            const WidgetSpan(child: GtGap.hXs()),
            WidgetSpan(
              child: GtIcon.withColor(
                GtIcons.verified,
                size: 10,
                color: context.palette.information.base,
                semanticsLabel:
                    verifiedSemanticsLabel ?? GtA11yStrings.verified,
              ),
            ),
          ],
        ],
        style: context.textStyles.body2Xs(color: context.palette.text.soft),
      ),
    );
    if (context.inSkeleton) {
      business = GtBone(child: business);
    }

    return Material(
      type: .transparency,
      child: Container(
        padding: (context.insets.defaultHorizontalInsets).add(
          EdgeInsets.only(top: toolbarHeight),
        ),
        color: Colors.transparent,
        child: Row(
          spacing: context.spacingBase,
          children: [
            GtAvatar(
              avatar: avatar,
              alignment: .centerLeft,
              initials: fullName.initials,
              gradient: context.gradients.appbarAvatarGradient,
              // White on the brand fill in both modes. text.white turns near-black
              // in dark palettes, where it is meant for fills that invert too.
              initialsColor: context.palette.staticColors.white,
              onPressed: onClickProfile,
              semanticsLabel: profileSemanticsLabel ?? GtA11yStrings.profile,
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  GtText(
                    "$_firstName,".upper,
                    semanticsLabel: "$_firstName,",
                    style: context.textStyles.h6(),
                    maxLines: 1,
                  ),
                  if (businessName.hasValue) business,
                ],
              ),
            ),
            GtIconButton(
              icon: GtIcons.trendUpSolid,
              onPressed: onClickStat,
              semanticLabel: statSemanticsLabel ?? GtA11yStrings.statistics,
              shape: .square,
              color: btnColor,
              variant: .stable,
              gradient: context.gradients.ghostGradient,
              size: .medium,
            ),
            GtIconButton(
              icon: GtIcons.bell,
              onPressed: onClickNotification,
              semanticLabel:
                  notificationSemanticsLabel ?? GtA11yStrings.notifications,
              shape: .square,
              color: btnColor,
              variant: .stable,
              gradient: context.gradients.ghostGradient,
              size: .medium,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize {
    return Size.fromHeight(kToolbarHeight);
  }
}
