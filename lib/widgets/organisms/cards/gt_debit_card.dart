import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Debit-card selection card with top text content and a bottom-stacked image.
///
/// Layout structure:
/// - Foreground row (title/subtitle + trailing chevron).
/// - Decorative/preview image pinned to the bottom-right.
class GtPaymentCardSelectionCard extends GtStatelessWidget {
  /// Overrides title style. Null preserves the current default.
  final TextStyle? titleStyle;

  /// Overrides title color. Null preserves the current default.
  final Color? titleColor;

  /// Overrides subtitle style. Null preserves the current default.
  final TextStyle? subtitleStyle;

  /// Overrides subtitle color. Null preserves the current default.
  final Color? subtitleColor;

  /// Overrides fee label style. Null preserves the current default.
  final TextStyle? feeLabelStyle;

  /// Overrides fee label color. Null preserves the current default.
  final Color? feeLabelColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Overrides fee padding. Null preserves the current default.
  final EdgeInsetsGeometry? feePadding;

  /// Overrides fee background color. Null preserves the current default.
  final Color? feeBackgroundColor;

  /// Overrides vertical spacing in logical pixels. Null preserves the current default.
  final double? verticalSpacing;

  /// Overrides fee spacing in logical pixels. Null preserves the current default.
  final double? feeSpacing;

  /// Overrides horizontal spacing in logical pixels. Null preserves the current default.
  final double? horizontalSpacing;

  /// Main card title.
  final String title;

  /// Optional supporting subtitle below the title.
  final String subtitle;

  /// Card preview/illustration displayed at the bottom-right of the container.
  final AppImageData? image;

  /// Tap callback for the whole card.
  final OnPressed? onPressed;

  /// Optional custom background color.
  ///
  /// Defaults to [GtPaletteBgColors.weak].
  final Color? backgroundColor;

  /// Optional fee badge text (e.g. "N1000" or "FREE").
  final String feeLabel;

  /// Creates a [GtPaymentCardSelectionCard].
  const GtPaymentCardSelectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.image,
    this.onPressed,
    this.backgroundColor,
    required this.feeLabel,
    this.titleStyle,
    this.titleColor,
    this.subtitleStyle,
    this.subtitleColor,
    this.feeLabelStyle,
    this.feeLabelColor,
    this.padding,
    this.feePadding,
    this.feeBackgroundColor,
    this.verticalSpacing,
    this.feeSpacing,
    this.horizontalSpacing,
  });

  /// Button style token for the card title.
  TextStyle _titleStyle(BuildContext context) {
    return context.textStyles.button(color: context.palette.text.strong);
  }

  /// Body 2XS style token for the optional subtitle.
  TextStyle _subtitleStyle(BuildContext context) {
    return context.textStyles
        .body2Xs(color: GtColors.neutral400.value)
        .copyWith(height: 1.45);
  }

  /// White label text shown inside the fee badge.
  TextStyle _feeLabelStyle(BuildContext context) {
    return context.textStyles.buttonXs(color: context.palette.text.white);
  }

  @override
  Widget build(BuildContext context) {
    final radius = context.borderRadius2Xl;
    final borderRadius = BorderRadius.only(
      topLeft: radius.topLeft,
      topRight: radius.topRight,
      bottomLeft: radius.bottomLeft,
    );

    return GtCard(
      padding: .zero,
      constraints: BoxConstraints(minHeight: context.dp(190.px)),
      border: .none,
      borderRadius: borderRadius,
      color: backgroundColor,
      child: Stack(
        children: [
          if (image != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: FractionalTranslation(
                translation: Offset(.015, 0),
                child: GtImage(
                  image: image,
                  width: context.dp(132.px),
                  height: context.dp(99.px),
                  fit: BoxFit.contain,
                  useDefaultSize: false,
                  isDecorative: true,
                ),
              ),
            ),
          Padding(
            padding: padding ?? context.insets.allDp(16.px),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: .start,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: .min,
                        crossAxisAlignment: .start,
                        children: [
                          GtText(
                            title.upper,
                            semanticsLabel: title,
                            style: GtTextStyleOverrides.resolve(
                              titleStyle,
                              _titleStyle(context),
                              titleColor,
                            ),
                          ),
                          if (subtitle.hasValue) ...[
                            (verticalSpacing == null
                                ? const GtGap.yXs()
                                : SizedBox(height: verticalSpacing)),
                            GtText(
                              subtitle.value.capitalise(true),
                              style: GtTextStyleOverrides.resolve(
                                subtitleStyle,
                                _subtitleStyle(context),
                                subtitleColor,
                              ),
                            ),
                          ],
                          (feeSpacing == null
                              ? const GtGap.yMd()
                              : SizedBox(height: feeSpacing)),
                          Container(
                            padding:
                                feePadding ??
                                context.insets.symmetricDp(
                                  horizontal: 5.px,
                                  vertical: 3.px,
                                ),
                            decoration: BoxDecoration(
                              color:
                                  feeBackgroundColor ??
                                  context.palette.bg.strong,
                              borderRadius: 5.circularBorderRadius,
                            ),
                            child: GtText(
                              feeLabel,
                              style: GtTextStyleOverrides.resolve(
                                feeLabelStyle,
                                _feeLabelStyle(context),
                                feeLabelColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    (horizontalSpacing == null
                        ? const GtGap.hBase()
                        : SizedBox(width: horizontalSpacing)),
                    GtIcon(
                      GtIcons.chevronRight,
                      variant: .soft,
                      size: context.dp(18.px),
                      alignment: Alignment.topRight,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Represents the visual tier or product variation of a payment card.
enum GtDebitCardType {
  /// Virtual digital card with a specialized patterned background.
  virtual,

  /// Standard Classic debit card tier.
  classic,

  /// Business corporate debit card tier.
  business,

  /// Premium Prime debit card tier.
  prime,

  /// High-tier World debit card featuring a multi-stop gradient.
  world,

  /// Kids debit card featuring a colorful decorative pattern.
  kid;

  /// Returns the background image provider associated with this card type, if any.
  ImageProvider? get backgroundImage => switch (this) {
    virtual => CachedNetworkImageProvider(GtNetworkImages.virtualCardBg),
    kid => CachedNetworkImageProvider(GtNetworkImages.kidsPattern),
    _ => null,
  };

  /// Returns the vector chip asset corresponding to the card tier.
  AppImageData? get chipImage => switch (this) {
    world => AppImageData(GtVectors.premiumChip),
    kid => AppImageData(GtVectors.chip),
    _ => AppImageData(GtVectors.simChip),
  };

  /// Returns the base background color resolved against the active [GtPalette].
  Color backgroundColor(GtPalette palette) => switch (this) {
    classic => palette.cardColors.classic,
    business => palette.cardColors.business,
    prime => palette.cardColors.prime,
    world => palette.cardColors.worldStop1,
    kid => palette.highlighted.base,
    virtual => palette.stable.base,
  };

  /// Returns the foreground icon/text color for the frozen overlay against the card.
  Color overlayColor(GtPalette palette) => switch (this) {
    prime => palette.staticColors.black,
    _ => backgroundColor(palette),
  };

  /// Returns the background gradient if this card type uses a gradient fill.
  Gradient? gradient(GtPalette palette) => switch (this) {
    world => palette.cardColors.worldGradient,
    _ => null,
  };

  /// Returns the primary text color for the cardholder label against this card type.
  Color textColor(GtPalette palette) => switch (this) {
    prime => palette.staticColors.black,
    _ => palette.staticColors.white,
  };

  /// Indicates whether this type represents a digital-only virtual card.
  bool get isVirtual => this == .virtual;
}

/// Represents the payment card processing network or issuer.
enum GtDebitCardIssuer {
  /// Mastercard payment network.
  mastercard,

  /// Mastercard payment network.
  premiumMastercard,

  /// Visa payment network.
  visa,

  /// Verve payment network.
  verve,

  /// AfriGO domestic card scheme.
  afrigo;

  /// Returns the branding logo asset for this issuer.
  AppImageData get logo => switch (this) {
    mastercard => AppImageData(GtVectors.masterCard),
    premiumMastercard => AppImageData(GtVectors.mastercardPremium),
    visa => AppImageData(GtVectors.visaCard),
    verve => AppImageData(GtVectors.verveCard),
    afrigo => AppImageData(GtVectors.afrigoCard),
  };

  /// How many times [GtDebitCardDimension.issuerLogoHeight] this logo is
  /// drawn. The premium mark sets its wordmark beneath the circles, which
  /// fill 29.8 of its 37.1 height, so it is drawn taller to give its circles
  /// the plain Mastercard mark's size.
  double get logoHeightFactor => switch (this) {
    premiumMastercard => 37.1 / 29.8,
    _ => 1,
  };
}

/// Represents standardized dimensional presets for debit card widgets.
enum GtDebitCardDimension {
  /// Compact presentation suitable for small lists, mini selectors, or badges.
  compact,

  /// Full-size card presentation suitable for wallets, details screens, and hero sections.
  regular;

  /// Width constraint for this card dimension.
  double get width => switch (this) {
    compact => 72.px,
    regular => 249.px,
  };

  /// Height constraint for this card dimension.
  double get height => switch (this) {
    compact => 46.px,
    regular => 159.px,
  };

  /// Internal padding for this card dimension.
  double get padding => switch (this) {
    compact => 4.63.px,
    regular => 16.px,
  };

  /// Height allocated for the issuing bank logo.
  double get bankLogoHeight => switch (this) {
    compact => 5.px,
    regular => 16.px,
  };

  /// Rendered width of the EMV chip graphic.
  double get chipWidth => switch (this) {
    compact => 10.px,
    regular => 35.px,
  };

  /// Rendered height of the payment issuer network logo.
  double get issuerLogoHeight => switch (this) {
    compact => 7.px,
    regular => 24.px,
  };
}

/// A widget representing a physical or virtual debit card visually.
///
/// Layout structure:
/// - Background color, gradient, or pattern image matching [type].
/// - Top row: Virtual card pill badge (if virtual) and bank logo.
/// - Middle: EMV chip graphic matching card tier.
/// - Bottom row: Card label / holder's name and payment network logo.
/// - Optional frozen state: Frosted overlay with snowflake icon and "FROZEN" indicator.
class GtDebitCard extends GtStatelessWidget {
  /// Overrides virtual chip text color. Null preserves the current default.
  final Color? virtualChipTextColor;

  /// Overrides label style. Null preserves the current default.
  final TextStyle? labelStyle;

  /// Overrides label color. Null preserves the current default.
  final Color? labelColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// Overrides gradient. Null preserves the current default.
  final Gradient? gradient;

  /// Overrides frozen overlay color. Null preserves the current default.
  final Color? frozenOverlayColor;

  /// Overrides frozen color. Null preserves the current default.
  final Color? frozenColor;

  /// Overrides frozen style. Null preserves the current default.
  final TextStyle? frozenStyle;

  /// Overrides virtual chip color. Null preserves the current default.
  final Color? virtualChipColor;

  /// Overrides virtual chip style. Null preserves the current default.
  final TextStyle? virtualChipStyle;

  /// Overrides virtual chip padding. Null preserves the current default.
  final EdgeInsetsGeometry? virtualChipPadding;

  /// The label or cardholder name displayed on the bottom-left of the card.
  final String label;

  /// The logo of the card provider (e.g., MasterCard, Visa). Defaults to [issuer]'s logo.
  final AppImageData? cardLogo;

  /// The logo of the issuing bank. Defaults to the Sterling Bank logo.
  final AppImageData? bankLogo;

  /// An optional background image provider for the card, overriding [type]'s default.
  final ImageProvider? backgroundImage;

  /// The alignment of the card within its parent widget. Defaults to [Alignment.center].
  final AlignmentGeometry alignment;

  /// Optional constraints to override the default dimensions of the card.
  final Size? size;

  /// An optional override for the card background color.
  final Color? backgroundColor;

  /// An optional override for text colors on the card, such as the card label.
  final Color? textColor;

  /// Tap callback for the whole card.
  final OnPressed? onPressed;

  /// The card tier or styling variant (e.g., Classic, Business, Prime, World, Virtual, Kid).
  final GtDebitCardType type;

  /// The payment network or issuer logo (e.g., MasterCard, Visa, Verve, AfriGO).
  final GtDebitCardIssuer issuer;

  /// The dimensional preset ([GtDebitCardDimension.regular] or [GtDebitCardDimension.compact]).
  final GtDebitCardDimension dimension;

  /// Whether the card is in a frozen state, displaying a frosted overlay.
  final bool isFrozen;

  /// Creates a [GtDebitCard].
  const GtDebitCard({
    this.labelStyle,
    this.labelColor,
    this.padding,
    this.gradient,
    this.frozenOverlayColor,
    this.frozenColor,
    this.frozenStyle,
    this.virtualChipColor,
    this.virtualChipStyle,
    this.virtualChipPadding,

    super.key,
    required this.label,
    this.cardLogo,
    this.bankLogo,
    this.backgroundImage,
    this.onPressed,
    this.alignment = .center,
    this.size,
    this.backgroundColor,
    this.textColor,
    this.type = .classic,
    this.issuer = .mastercard,
    this.dimension = .regular,
    this.isFrozen = false,
    this.virtualChipTextColor,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? bgImage = backgroundImage ?? type.backgroundImage;
    AppImageData defaultCardLogo = issuer.logo;
    double logoHeightFactor = cardLogo == null ? issuer.logoHeightFactor : 1;
    AppImageData defaultBankLogo = AppImageData(GtVectors.sterling);
    Color? defaultBgColor = type.backgroundColor(context.palette);
    Color? defaultTextColor = type.textColor(context.palette);
    DecorationImage? decorationImage;
    BorderRadius? borderRadius = switch (dimension) {
      .regular => context.borderRadius2Xl,
      .compact => context.borderRadiusXs,
    };
    TextStyle labelTextStyle = switch (dimension) {
      .regular => context.textStyles.button2s(
        color: textColor ?? defaultTextColor,
      ),
      _ => context.textStyles.buttonXxs(color: textColor ?? defaultTextColor),
    };

    if (bgImage is NetworkImage) {
      bgImage = CachedNetworkImageProvider(bgImage.url);
    }

    if (bgImage case ImageProvider image) {
      decorationImage = DecorationImage(
        image: image,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      );
    }

    return Align(
      alignment: alignment,
      child: GtCard(
        onPressed: onPressed,
        padding: .zero,
        constraints: BoxConstraints(
          maxHeight: size?.height ?? context.dp(dimension.height),
          maxWidth: size?.width ?? context.dp(dimension.width),
        ),
        image: decorationImage,
        border: .none,
        borderRadius: borderRadius,
        color: backgroundColor ?? defaultBgColor,
        gradient: gradient ?? type.gradient(context.palette),
        child: Stack(
          children: [
            Padding(
              padding: padding ?? context.insets.allDp(dimension.padding),
              child: Column(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: .center,
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      if (type.isVirtual)
                        _VirtualCardChip(
                          dimension,
                          backgroundColor: virtualChipColor,
                          style: virtualChipStyle,
                          textColor: virtualChipTextColor,
                          padding: virtualChipPadding,
                          key: Key("virtual-debit-card-chip-$label"),
                        ),
                      const Spacer(),
                      GtImage(
                        image: bankLogo ?? defaultBankLogo,
                        useDefaultSize: false,
                        alignment: .centerRight,
                        height: context.dp(dimension.bankLogoHeight),
                        isDecorative: true,
                      ),
                    ],
                  ),
                  GtImage(
                    image: type.chipImage,
                    useDefaultSize: false,
                    isDecorative: true,
                    width: context.dp(dimension.chipWidth),
                    alignment: .centerLeft,
                  ),
                  Row(
                    crossAxisAlignment: .end,
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Flexible(
                        child: GtText(
                          label.upper,
                          semanticsLabel: label,
                          maxLines: 1,
                          style: GtTextStyleOverrides.resolve(
                            labelStyle,
                            labelTextStyle,
                            labelColor,
                          ),
                        ),
                      ),
                      GtImage(
                        image: cardLogo ?? defaultCardLogo,
                        alignment: .centerRight,
                        useDefaultSize: false,
                        isDecorative: true,
                        height:
                            context.dp(dimension.issuerLogoHeight) *
                            logoHeightFactor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isFrozen) ...[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color:
                        frozenOverlayColor ??
                        context.palette.staticColors.white.setOpacity(.7),
                  ),
                ),
              ),

              Positioned.fill(
                child: _FrozenCardOverlay(
                  dimension,
                  frozenColor ??
                      backgroundColor ??
                      type.overlayColor(context.palette),
                  style: frozenStyle,
                  textColor: frozenColor,
                  key: Key("frozent-card-overlay-$label"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The "virtual" chip on a virtual card, scaled to its [dimension].
class _VirtualCardChip extends GtStatelessWidget {
  /// Overrides style. Null preserves the current default.
  final TextStyle? style;

  /// Overrides text color. Null preserves the current default.
  final Color? textColor;

  /// Overrides background color. Null preserves the current default.
  final Color? backgroundColor;

  /// Overrides padding. Null preserves the current default.
  final EdgeInsetsGeometry? padding;

  /// The card size the chip is scaled for.
  final GtDebitCardDimension dimension;

  /// Creates a [_VirtualCardChip].
  const _VirtualCardChip(
    this.dimension, {
    this.style,
    this.textColor,
    this.backgroundColor,
    this.padding,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final insets = context.insets;

    final radius = switch (dimension) {
      .compact => 1.45.px,
      _ => 5.px,
    };

    return Container(
      padding:
          padding ??
          switch (dimension) {
            .compact => insets.symmetricDp(
              horizontal: 1.45.px,
              vertical: .96.px,
            ),
            _ => insets.allDp(5.px),
          },
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.dp(radius)),
        color: backgroundColor ?? context.palette.bg.weak,
      ),
      child: FittedBox(
        fit: .scaleDown,
        child: GtText(
          "virtual".utr(),
          textAlign: .center,
          style: GtTextStyleOverrides.resolve(
            style,
            context.textStyles.buttonXs(),
            textColor,
          ),
        ),
      ),
    );
  }
}

/// The snowflake and "frozen" label laid over a frozen card, scaled to its
/// [dimension].
class _FrozenCardOverlay extends GtStatelessWidget {
  /// Overrides style. Null preserves the current default.
  final TextStyle? style;

  /// Overrides text color. Null preserves the current default.
  final Color? textColor;

  /// The card size the overlay is scaled for.
  final GtDebitCardDimension dimension;

  /// The color of the snowflake and, unless [textColor] overrides it, the
  /// label.
  final Color color;

  /// Creates a [_FrozenCardOverlay].
  const _FrozenCardOverlay(
    this.dimension,
    this.color, {
    this.style,
    this.textColor,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final iconSize = switch (dimension) {
      .compact => 16.px,
      _ => 22.px,
    };
    final lineHeight = switch (dimension) {
      .compact => 12.0,
      _ => 24.0,
    };

    return Column(
      crossAxisAlignment: .center,
      mainAxisAlignment: .center,
      children: [
        GtIcon.withColor(
          GtIcons.snowFlake,
          size: context.dp(iconSize),
          color: color,
        ),
        Flexible(
          child: GtText(
            "frozen".ctr(),
            style: GtTextStyleOverrides.resolve(
              style,
              context.textStyles.bodyXs(
                color: color,
                heightPx: lineHeight,
                weight: .w500,
              ),
              textColor,
            ),
            textAlign: .center,
          ),
        ),
      ],
    );
  }
}
