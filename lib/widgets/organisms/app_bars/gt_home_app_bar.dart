import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A specialized app bar for the home screen featuring a user avatar and quick action icons.
///
/// Every button is drawn as raised glass (see [GtButton.enableGlassEffect])
/// over the [GtPalette.primary] alpha-10 fill.
class GtHomeAppBar extends GtStatelessWidget implements PreferredSizeWidget {
  /// Optional avatar image data for the current user.
  final AppImageData? avatar;

  /// The full name of the user, used to generate initials if [avatar] is absent.
  final String? userFullName;

  /// Callback triggered when the search icon is pressed.
  final OnPressed? onClickSearch;

  /// Callback triggered when the hide/visibility icon is pressed.
  final OnPressed? onClickHide;

  /// Callback triggered when the notification icon is pressed.
  final OnPressed? onClickNotification;

  /// Callback triggered when the messages icon is pressed.
  final OnPressed? onClickHelp;

  /// Callback triggered when the account toggle button is pressed.
  final OnPressed? onToggleAccounts;

  /// Callback triggered when the avatar is pressed.
  final OnPressed? onClickAvatar;

  /// Whether the avatar is drawn as a skeleton while the user's profile loads.
  /// Defaults to false.
  ///
  /// Only the avatar is boned. The help, search, hide and notification buttons
  /// and the account toggle stay real and usable, since none of them waits on
  /// the profile.
  final bool isLoading;

  /// The label shown on the account toggle button.
  ///
  /// Required whenever [onToggleAccounts] is supplied — the two together form
  /// the account switcher, and the button would otherwise render unlabelled.
  final String? toggleAccountText;

  /// An accessible name for the help button, already localised.
  ///
  /// Defaults to [GtA11yStrings.help], "Help".
  final String? helpSemanticsLabel;

  /// An accessible name for the search button, already localised.
  ///
  /// Defaults to [MaterialLocalizations.searchFieldLabel], "Search".
  final String? searchSemanticsLabel;

  /// An accessible name for the hide/visibility button, already localised.
  ///
  /// Defaults to [GtA11yStrings.showBalance] while [isBalanceHidden] is true,
  /// and to [GtA11yStrings.hideBalance] otherwise, so the name says what a
  /// press will do.
  final String? hideSemanticsLabel;

  /// An accessible name for the notification button, already localised.
  ///
  /// Defaults to [GtA11yStrings.notifications], "Notifications".
  final String? notificationSemanticsLabel;

  /// An accessible name for the avatar, which [onClickAvatar] usually uses to
  /// open the profile.
  ///
  /// Defaults to [GtA11yStrings.profile], "Profile".
  final String? avatarSemanticsLabel;

  /// Whether the balances the hide button controls are hidden.
  ///
  /// Only names the hide button for screen readers. Defaults to false.
  final bool isBalanceHidden;

  /// An accessible name for the account toggle button, already localised.
  ///
  /// Replaces [toggleAccountText] for screen readers; when absent, the visible
  /// text is announced instead. Supply it when the visible label alone doesn't
  /// say what the button does (e.g. "Switch account").
  final String? toggleAccountSemanticsLabel;

  /// Creates a [GtHomeAppBar].
  ///
  /// [toggleAccountText] must be supplied whenever [onToggleAccounts] is; this
  /// is asserted in debug builds.
  const GtHomeAppBar({
    this.avatar,
    this.onClickSearch,
    this.onClickHide,
    this.onClickNotification,
    this.userFullName,
    this.onClickAvatar,
    this.isLoading = false,
    this.onClickHelp,
    this.onToggleAccounts,
    this.toggleAccountText,
    this.helpSemanticsLabel,
    this.searchSemanticsLabel,
    this.hideSemanticsLabel,
    this.notificationSemanticsLabel,
    this.avatarSemanticsLabel,
    this.isBalanceHidden = false,
    this.toggleAccountSemanticsLabel,
    super.key,
  }) : assert(
         onToggleAccounts == null || toggleAccountText != null,
         'GtHomeAppBar.toggleAccountText must be provided when '
         'onToggleAccounts is set, otherwise the account toggle renders '
         'without a label.',
       );

  @override
  Widget build(BuildContext context) {
    final toolbarHeight = MediaQuery.paddingOf(context).top;
    final avatarColor = context.palette.primary.dark;
    final iconColor = switch (context.isInDarkMode) {
      true => context.palette.primary.base,
      _ => context.palette.primary.darker,
    };

    Widget userAvatar = GtAvatar(
      avatar: avatar,
      alignment: .centerLeft,
      initials: AppHelpers.getInitials(userFullName),
      bgColor: avatarColor,
      // White on the brand fill in both modes. text.white turns near-black
      // in dark palettes, where it is meant for fills that invert too.
      initialsColor: context.palette.staticColors.white,
      forceGradiant: false,
      onPressed: onClickAvatar,
      semanticsLabel: onClickAvatar == null
          ? null
          : avatarSemanticsLabel ?? GtA11yStrings.profile,
      size: context.dp(42.px),
    );
    if (isLoading) {
      userAvatar = GtSkeleton(child: userAvatar);
    }

    final actions = [
      if (onClickHelp != null)
        GtIconButton(
          icon: GtIcons.messages,
          iconColor: iconColor,
          onPressed: onClickHelp!,
          semanticLabel: helpSemanticsLabel ?? GtA11yStrings.help,
          shape: .round,
          variant: .secondary,
          enableGlassEffect: true,
          size: .regular,
        ),
      if (onClickSearch != null)
        GtIconButton(
          icon: GtIcons.magnifier,
          iconColor: iconColor,
          onPressed: onClickSearch!,
          semanticLabel: searchSemanticsLabel ?? GtA11yStrings.search(context),
          shape: .round,
          variant: .secondary,
          enableGlassEffect: true,
          size: .regular,
        ),
      if (onClickHide != null)
        GtIconButton(
          icon: GtIcons.hide,
          iconColor: iconColor,
          onPressed: onClickHide!,
          semanticLabel:
              hideSemanticsLabel ??
              (isBalanceHidden
                  ? GtA11yStrings.showBalance
                  : GtA11yStrings.hideBalance),
          shape: .round,
          variant: .secondary,
          enableGlassEffect: true,
          size: .regular,
        ),
      if (onClickNotification != null)
        GtIconButton(
          icon: GtIcons.bell,
          iconColor: iconColor,
          onPressed: onClickNotification!,
          semanticLabel:
              notificationSemanticsLabel ?? GtA11yStrings.notifications,
          shape: .round,
          variant: .secondary,
          enableGlassEffect: true,
          size: .regular,
        ),
      if (onToggleAccounts != null)
        GtRaisedButton(
          text: toggleAccountText,
          trailing: GtIcons.chevronDownOutline,
          onPressed: onToggleAccounts!,
          semanticLabel: toggleAccountSemanticsLabel,
          cornerRadius: context.borderRadiusFull,
          textColor: iconColor,
          variant: .secondary,
          enableGlassEffect: true,
          size: .regular,
          contentPadding: context.insets.symmetricDp(horizontal: 8.px),
          iconSize: context.dp(12.px),
          iconSpacing: context.dp(4.px),
          textCase: .title,
          style: context.textStyles.labelXs(
            color: iconColor,
            weight: .w600,
            heightPx: 12,
          ),
        ),
    ];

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
            userAvatar,
            Expanded(child: _fitted(context, actions)),
          ],
        ),
      ),
    );
  }

  /// Right-aligns [actions] in the space beside the avatar, scaling them down
  /// only when they don't fit.
  ///
  /// The account toggle's label grows with the text scale, and at the 1.1 cap
  /// the row is a few pixels too wide for a 375 wide phone.
  Widget _fitted(BuildContext context, List<Widget> actions) {
    return Align(
      alignment: .centerRight,
      child: FittedBox(
        fit: .scaleDown,
        child: Row(
          mainAxisSize: .min,
          spacing: context.spacingBase,
          children: actions,
        ),
      ),
    );
  }

  @override
  Size get preferredSize {
    return Size.fromHeight(kToolbarHeight);
  }
}
