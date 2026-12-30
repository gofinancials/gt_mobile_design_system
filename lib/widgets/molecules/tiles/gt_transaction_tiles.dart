import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A circular leading badge for a transaction, showing up to two initials
/// over a gradient.
///
/// By default the gradient is resolved from the initials by
/// [StringGradientResolutionExtension.toGradient], so the same initials
/// always get the same colors. [GtTransactionListTile] falls back to this
/// badge when it has no leading widget.
///
/// An optional [tag], such as the logo of the counterparty's bank, sits on
/// the bottom-right edge of the badge, placed and sized as on [GtAvatar].
///
/// The badge is announced as an image named by [semanticsLabel]. When it is
/// [isDecorative], or has no [semanticsLabel], it is left out of the
/// semantics tree, so screen readers never read the initials out.
///
/// {@category molecules}
/// {@category tiles}
class GtTransactionLeading extends GtStatelessWidget {
  /// The text to show in the badge, usually the initials of the
  /// transaction's counterparty.
  ///
  /// Longer text, such as a full name, is shortened by [text], and blank
  /// text shows `%` instead. It also seeds the default [gradient].
  final String initials;

  /// Optional custom style override for the initials.
  ///
  /// Defaults to [GtTextStyles.bodyXs] at weight 700.
  final TextStyle? style;

  /// Optional background gradient override.
  ///
  /// Defaults to the gradient resolved from [text] by
  /// [StringGradientResolutionExtension.toGradient], unless [color] is set.
  final Gradient? gradient;

  /// A solid background color, drawn instead of the default gradient.
  ///
  /// Don't combine it with [gradient]: a [ShapeDecoration] can't paint both.
  final Color? color;

  /// The diameter of the badge. Defaults to 38dp.
  final double? size;

  /// Optional padding between the edge of the badge and the initials.
  final EdgeInsetsGeometry? padding;

  /// An accessible name for the badge, already localised.
  ///
  /// Supply the person or entity the transaction is with. Leave it unset, or
  /// set [isDecorative], when that name is already on screen beside the
  /// badge, as it is in [GtTransactionListTile].
  final String? semanticsLabel;

  /// Whether this badge is purely decorative.
  ///
  /// Decorative badges are excluded from the semantics tree. Prefer setting
  /// this explicitly over simply omitting [semanticsLabel], so the intent is
  /// visible to readers and to the lint that flags unlabelled graphics.
  final bool isDecorative;

  /// An optional miniature widget overlaid at the bottom-right corner of the
  /// badge, such as the logo of the counterparty's bank.
  ///
  /// It is nudged a tenth of its size past the edge, as on [GtAvatar], and is
  /// never clipped. It is left out of the semantics tree with the initials,
  /// so fold anything it conveys, such as the bank's name, into
  /// [semanticsLabel].
  final Widget? tag;

  /// The size of the square [tag] overlay. Defaults to 40% of [size].
  final double? tagSize;

  /// Creates a [GtTransactionLeading] showing [initials].
  const GtTransactionLeading(
    this.initials, {
    this.gradient,
    this.size,
    this.style,
    this.color,
    this.padding,
    this.semanticsLabel,
    this.isDecorative = false,
    this.tag,
    this.tagSize,
    super.key,
  });

  /// The text drawn in the badge.
  ///
  /// Uses [initials] as-is when it is one or two characters long. Longer text
  /// is shortened with `String.initials`, which takes the first letters of the
  /// first and last words, or the first two letters of a single word. Blank
  /// [initials] show `%`.
  String get text {
    String text_ = initials.hasValue ? initials : "%";
    if (text_.length > 2) text_ = text_.initials ?? "${text_[0]}${text_[1]}";
    return text_;
  }

  /// Whether the badge is announced to assistive technologies.
  ///
  /// Only when it is not [isDecorative] and has a [semanticsLabel].
  bool get _isAnnounced => !isDecorative && semanticsLabel.hasValue;

  @override
  Widget build(BuildContext context) {
    final textStyle = context.textStyles.bodyXs(weight: .w700, heightPx: 19);
    final diameter = size ?? context.dp(38);

    Widget badge = Container(
      width: size,
      height: size,
      padding: padding,
      alignment: .center,
      constraints: .tight(.square(diameter)),
      decoration: ShapeDecoration(
        shape: CircleBorder(),
        gradient: color == null
            ? gradient ?? text.toGradient(context)
            : gradient,
        color: color,
      ),
      child: GtText(
        text,
        maxLines: 1,
        textAlign: .center,
        style: style ?? textStyle,
      ),
    );

    if (tag != null) {
      badge = Stack(
        children: [
          badge,
          Positioned(
            bottom: 0,
            right: 0,
            child: FractionalTranslation(
              translation: const Offset(.1, .1),
              child: GtSquareConstrainedBox(
                tagSize ?? diameter * 0.4,
                child: tag,
              ),
            ),
          ),
        ],
      );
    }

    if (context.inSkeleton) {
      badge = GtBone(shape: .circle, child: badge);
    }

    return GtSemantics(
      role: _isAnnounced ? .image : .none,
      label: _isAnnounced ? semanticsLabel : null,
      excludeDescendants: true,
      child: badge,
    );
  }
}

/// A collection of specialized list tiles for transaction-related UI.
///
/// Includes [GtTransactionListTile] for displaying financial transactions
/// and [GtTransactionParticipantListTile] for displaying participants (sender/receiver).

/// A specialized list tile for displaying financial transactions.
///
/// Includes the transaction name, amount (styled conditionally based on whether
/// it is a debit), and a subtitle for details like the date.
///
/// {@category molecules}
/// {@category tiles}
class GtTransactionListTile extends GtStatelessWidget {
  /// The widget to display at the start of the tile, typically an icon or logo.
  final Widget? leading;

  /// The name or description of the transaction.
  final String name;

  /// Additional details about the transaction, such as the date or time.
  final String subtitle;

  /// The monetary value of the transaction.
  final num amount;

  /// Indicates whether the transaction is a debit (true) or credit (false). Affects the color styling of the amount.
  final bool isDebit;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnPressed? onTap;

  /// The size (width and height) of the square leading widget. Defaults to 36.
  final double leadingSize;

  /// The currency used for formatting the amount. Defaults to `AppStrings.naira`.
  final String currency;

  /// Determines if amount is masked
  final bool maskAmount;

  /// Optional custom style override for the [name] text.
  ///
  /// Defaults to [GtTextStyles.labelS] at weight 500, with no tracking.
  final TextStyle? nameStyle;

  /// Optional custom style override for the [subtitle] text.
  ///
  /// Defaults to [GtTextStyles.bodyXs] at weight 500 in the sub text color,
  /// with no tracking.
  final TextStyle? subtitleStyle;

  /// Optional custom style override for the [amount] text.
  ///
  /// Defaults to [GtTextStyles.labelS] at weight 600 in the debit or credit
  /// color, with no tracking.
  final TextStyle? amountStyle;

  /// Determines the maximum number of lines for the name and amount.
  final int? maxLines;

  /// Optional horizontal spacing override.
  final double? verticalSpacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Creates a [GtTransactionListTile].
  const GtTransactionListTile(
    this.name, {
    super.key,
    required this.subtitle,
    required this.amount,
    required this.isDebit,
    this.leading,
    this.leadingSize = 36,
    this.onTap,
    this.currency = AppStrings.naira,
    this.maskAmount = false,
    this.nameStyle,
    this.subtitleStyle,
    this.amountStyle,
    this.maxLines = 1,
    this.verticalSpacing,
    this.horizontalSpacing,
    this.padding,
  });

  /// Creates a skeleton of this tile, standing in for a transaction that is still
  /// loading.
  ///
  /// The tile is laid out with placeholder data under its own [GtSkeleton], so
  /// it shows only bones in the real tile's layout and announces nothing.
  /// Inside a [GtSkeletonList] or another skeleton it joins that skeleton's
  /// sweep.
  ///
  /// [leadingSize] matches the real tile's, so the two line up.
  const factory GtTransactionListTile.skeleton({Key? key, double leadingSize}) =
      _GtTransactionListTileSkeleton;

  /// The amount as drawn: masked when [maskAmount] is set, shortened past a
  /// hundred million, and signed with `+` for a credit.
  ///
  /// [isDebit] carries the direction, so a negative [amount] is drawn by its
  /// size: the formatter keeps a minus sign since Foundation v0.0.73.
  String get _formattedAmount {
    final size = amount.abs();
    if (maskAmount) return '*' * ("$size".length).clamp(4, 10);
    final bool isLong = size >= 100_000_000;
    final formatted = isLong
        ? size.asCurrencyShort(currency)
        : size.asCurrency(currency);
    if (!isDebit) return "+$formatted";
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.textStyles;
    final amountColor = switch (isDebit) {
      true => palette.text.strong,
      _ => palette.success.darker,
    };
    Widget icon = GtTransactionLeading(
      name.initials.value,
      size: leadingSize,
      isDecorative: true,
    );

    if (leading != null) {
      icon = GtSquareConstrainedBox(leadingSize, child: leading);
    }

    final titleStyle = style.labelS(weight: .w500);
    final valueStyle = style.labelS(color: amountColor, weight: .w600);
    final subStyle = style.bodyXs(color: palette.text.sub, weight: .w500);

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingBase,
          children: [
            icon,
            Expanded(
              child: Column(
                spacing: verticalSpacing ?? context.spacingXs,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: horizontalSpacing ?? context.spacingBase,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: GtText(
                          name,
                          style: nameStyle ?? titleStyle,
                          textAlign: .start,
                          overflow: .ellipsis,
                          maxLines: maxLines,
                        ),
                      ),
                      GtText(
                        _formattedAmount,
                        // The asterisks would be read one by one.
                        semanticsLabel: maskAmount
                            ? GtA11yStrings.amountHidden
                            : null,
                        style: amountStyle ?? valueStyle,
                        textAlign: .end,
                        overflow: .ellipsis,
                        maxLines: maxLines,
                      ),
                    ],
                  ),
                  GtText(
                    subtitle,
                    style: subtitleStyle ?? subStyle,
                    textAlign: .start,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A specialized list tile designed for payment and checkout summaries.
///
/// Displays payment [title], [subtitle] (e.g. account details or dates),
/// formatted monetary [amount], optional [fees] breakdown text, and leading icon/avatar.
///
/// {@category molecules}
/// {@category tiles}
class GtPaymentListTile extends GtStatelessWidget {
  /// Overrides name color. Null preserves the current default.
  final Color? nameColor;

  /// Overrides subtitle color. Null preserves the current default.
  final Color? subtitleColor;

  /// Overrides amount color. Null preserves the current default.
  final Color? amountColor;

  /// Overrides fees style. Null preserves the current default.
  final TextStyle? feesStyle;

  /// Overrides fees color. Null preserves the current default.
  final Color? feesColor;

  /// The widget to display at the start of the tile, typically an icon or avatar.
  final Widget? leading;

  /// The primary title or name of the payment.
  final String title;

  /// Additional details about the payment, such as the account number, biller, or date.
  final String subtitle;

  /// The monetary value of the payment.
  final String amount;

  /// Optional fee or surcharge breakdown text displayed below the amount.
  final String? fees;

  /// The callback triggered when the tile is tapped. Provides light haptic feedback.
  final OnPressed? onTap;

  /// The size (width and height) of the square leading widget. Defaults to 32.
  final double leadingSize;

  /// The currency used for formatting the amount. Defaults to [AppStrings.naira].
  final String currency;

  /// Determines if the amount is masked.
  final bool maskAmount;

  /// Optional custom style override for the [title] text.
  final TextStyle? nameStyle;

  /// Optional custom style override for the [subtitle] text.
  final TextStyle? subtitleStyle;

  /// Optional custom style override for the [amount] text.
  final TextStyle? amountStyle;

  /// Optional horizontal spacing override.
  final double? verticalSpacing;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Creates a [GtPaymentListTile].
  const GtPaymentListTile(
    this.title, {
    super.key,
    required this.subtitle,
    required this.amount,
    this.fees,
    this.leading,
    this.leadingSize = 32,
    this.onTap,
    this.currency = AppStrings.naira,
    this.maskAmount = false,
    this.nameStyle,
    this.subtitleStyle,
    this.amountStyle,
    this.verticalSpacing,
    this.horizontalSpacing,
    this.padding,
    this.nameColor,
    this.subtitleColor,
    this.amountColor,
    this.feesStyle,
    this.feesColor,
  });

  /// Creates a skeleton of this tile, standing in for a payment that is still
  /// loading.
  ///
  /// The tile is laid out with placeholder data under its own [GtSkeleton], so
  /// it shows only bones in the real tile's layout and announces nothing.
  /// Inside a [GtSkeletonList] or another skeleton it joins that skeleton's
  /// sweep.
  ///
  /// [leadingSize] sets the diameter of the placeholder badge.
  factory GtPaymentListTile.skeleton({Key? key, double leadingSize}) =
      _GtPaymentListTileSkeleton;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.textStyles;
    final subStyle = style.subHead3_5xs(color: palette.text.sub);

    return GtInkWell(
      role: .button,
      borderRadius: .zero,
      onTap: onTap,
      child: Padding(
        padding: padding ?? context.insets.symmetricDp(vertical: 8.px),
        child: Row(
          spacing: horizontalSpacing ?? context.spacingBase,
          crossAxisAlignment: .start,
          children: [
            ?leading,
            Expanded(
              child: Row(
                spacing: horizontalSpacing ?? context.spacingBase,
                crossAxisAlignment: .start,
                children: [
                  Expanded(
                    child: Column(
                      spacing: verticalSpacing ?? context.spacingSm,
                      crossAxisAlignment: .start,
                      children: [
                        GtText(
                          title,
                          style: GtTextStyleOverrides.resolve(
                            nameStyle,
                            style.labelS(weight: .w500),
                            nameColor,
                          ),
                          maxLines: 1,
                          textAlign: TextAlign.start,
                        ),
                        GtText(
                          subtitle,
                          style: GtTextStyleOverrides.resolve(
                            subtitleStyle,
                            subStyle,
                            subtitleColor,
                          ),
                          textAlign: .start,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .end,
                      children: [
                        GtText(
                          amount,
                          style: GtTextStyleOverrides.resolve(
                            amountStyle,
                            style.labelM(weight: .w600),
                            amountColor,
                          ),
                          textAlign: .end,
                          maxLines: 1,
                        ),
                        if (fees.hasValue)
                          GtText(
                            fees,
                            style: GtTextStyleOverrides.resolve(
                              feesStyle,
                              subtitleStyle ?? subStyle,
                              feesColor,
                            ),
                            textAlign: .end,
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A list tile specifically designed to display the participants (sender or
/// receiver) of a transaction, showing a superscript label (e.g., 'to', 'from').
///
/// {@category molecules}
/// {@category tiles}
class GtTransactionParticipantListTile extends GtStatelessWidget {
  /// The primary name or title of the participant.
  final String title;

  /// Optional additional details about the participant, such as an account number or balance.
  final String? subtitle;

  /// A small label displayed above the title, indicating the role or direction (e.g., 'to', 'from').
  final String? superscript;

  /// An optional widget to display at the start of the tile, typically an avatar or logo.
  final Widget? leading;

  /// An optional widget to display at the end of the tile, typically an action icon.
  final Widget? trailing;

  /// How the children should be placed along the cross axis.
  ///
  /// Defaults to [CrossAxisAlignment.end].
  final CrossAxisAlignment crossAxisAlignment;

  /// Custom styling for the [subtitle] text.
  final TextStyle? subStyle;

  /// Custom styling for the [title] text.
  final TextStyle? titleStyle;

  /// Custom styling for the [superscript] text.
  final TextStyle? superscriptStyle;

  /// The maximum number of lines to display for the [title], [subtitle], and [superscript].
  final int? maxLines;

  /// Optional spacer widget to place between the subtitle and the trailing widget.
  final Widget? subSpacer;

  /// Optional horizontal spacing override.
  final double? horizontalSpacing;

  /// Whether a [title] too long for its space is shortened from the middle,
  /// keeping its head and tail, rather than from the end. Defaults to false.
  ///
  /// Set it for titles whose end carries their meaning, such as an account
  /// name followed by its number. See [GtText.middleEllipsis]. With a null
  /// [maxLines] the title is then held to one line.
  final bool titleMiddleEllipsis;

  /// Creates a [GtTransactionParticipantListTile].
  const GtTransactionParticipantListTile(
    this.title, {
    super.key,
    this.subtitle,
    this.leading,
    this.crossAxisAlignment = CrossAxisAlignment.end,
    this.trailing,
    this.superscript,
    this.subStyle,
    this.titleStyle,
    this.superscriptStyle,
    this.maxLines,
    this.subSpacer,
    this.horizontalSpacing,
    this.titleMiddleEllipsis = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.textStyles;
    final defaultSubStyle = style.subHead2xs(color: palette.text.soft);
    final defaultSupStyle = style.title2xs(color: palette.text.disabled);

    return Row(
      crossAxisAlignment: crossAxisAlignment,
      spacing: horizontalSpacing ?? context.spacingMd,
      children: [
        ?leading,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: switch (crossAxisAlignment) {
              .center => MainAxisAlignment.center,
              .start => MainAxisAlignment.start,
              _ => MainAxisAlignment.end,
            },
            children: [
              if (superscript.hasValue)
                GtText(
                  superscript?.upper,
                  semanticsLabel: superscript,
                  style: superscriptStyle ?? defaultSupStyle,
                  maxLines: 1,
                ),
              GtText(
                title,
                style: titleStyle ?? style.buttonS(),
                maxLines: maxLines,
                overflow: maxLines != null ? .ellipsis : null,
                middleEllipsis: titleMiddleEllipsis,
              ),
              if (subtitle.hasValue) ...[
                subSpacer ?? const GtGap.ySm(),
                GtText(
                  subtitle,
                  style: subStyle ?? defaultSubStyle,
                  maxLines: maxLines,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null)
          ConstrainedBox(
            constraints: BoxConstraints.tight(Size.square(24)),
            child: trailing,
          ),
      ],
    );
  }
}

/// A private skeleton of [GtTransactionListTile], laid out with placeholder data under its
/// own [GtSkeleton].
class _GtTransactionListTileSkeleton extends GtTransactionListTile {
  /// Creates a [_GtTransactionListTileSkeleton].
  const _GtTransactionListTileSkeleton({super.key, super.leadingSize})
    : super(
        'Transfer to Adaeze Okafor',
        subtitle: '12 Sep, 10:42',
        amount: 25000,
        isDebit: true,
      );

  @override
  Widget build(BuildContext context) {
    return GtSkeleton(
      child: Builder(builder: (context) => super.build(context)),
    );
  }
}

/// A private skeleton of [GtPaymentListTile], laid out with placeholder data under its
/// own [GtSkeleton].
class _GtPaymentListTileSkeleton extends GtPaymentListTile {
  /// Creates a [_GtPaymentListTileSkeleton].
  _GtPaymentListTileSkeleton({super.key, super.leadingSize})
    : super(
        'Electricity bill',
        subtitle: 'Meter 0123 4567 890',
        amount: '₦25,000.00',
        fees: 'Fee ₦100.00',
        leading: GtTransactionLeading(
          'EB',
          size: leadingSize,
          isDecorative: true,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return GtSkeleton(
      child: Builder(builder: (context) => super.build(context)),
    );
  }
}
