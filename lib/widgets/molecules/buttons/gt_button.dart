import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// Defines the standard sizes available for Go Tech buttons.
enum GtButtonSize {
  /// A pill style extra small button with a baseline height of 20.
  pill(24),

  /// An extra small button with a baseline height of 28.
  xsmall(28),

  /// A small button with a baseline height of 32.
  small(32),

  /// A regular button with a baseline height of 36, between [small] and
  /// [medium].
  regular(36),

  /// A medium button with a baseline height of 40.
  medium(40),

  /// A large button with a baseline height of 48.
  large(48),

  /// A xtra large button with a baseline height of 48.
  xlarge(54);

  /// Creates a [GtButtonSize].
  const GtButtonSize(this.value);

  /// The baseline height value in logical pixels.
  final double value;
}

/// Defines the standard visual styles or variants available for Go Tech buttons.
enum GtButtonVariant {
  /// The primary button style, typically used for the most important actions.
  primary,

  /// A destructive button style, used for critical actions like delete or remove.
  destructive,

  /// A secondary button style for alternative or less important actions.
  secondary,

  /// A secondary destructive button style, used actions like delete or remove.
  destructiveAlt,

  /// A white button style, often used on dark backgrounds or for high contrast.
  white,

  /// A featured button style, used to highlight special or premium actions.
  featured,

  /// A featured alt button style, used to highlight special or premium actions.
  featuredAlt,

  /// An informational button style, used to convey neutral or general information.
  info,

  /// A success button style, used to confirm positive or successful actions.
  success,

  /// A warning button style, used to indicate caution or potential issues.
  warning,

  /// A highlighted button style, used to draw extra attention to an action.
  highlighted,

  /// A stable button style, used to indicate a neutral, grounded state.
  stable,

  /// A verified button style, used in contexts involving trust or authentication.
  verified,

  /// An away button style, used to indicate an inactive, paused, or absent state.
  away,

  /// A neutral button style, typically used for less prominent or background actions.
  neutral,

  /// A solid black button style, used for high contrast or specific branding requirements.
  black,

  /// An alternative neutral button style, offering a subtle variation from the standard neutral.
  neutralAlt,
}

/// An abstract base class providing common properties and structural styling
/// logic for Go Tech buttons.
///
/// This class centralizes the calculation of button dimensions, padding, and
/// basic shape characteristics to ensure consistency across different button types.
abstract class GtButton extends GtStatelessWidget {
  /// The callback that is called when the button is tapped or otherwise activated.
  final OnPressed onPressed;

  /// The size category of the button, determining its height and default padding.
  /// Defaults to [GtButtonSize.large].
  final GtButtonSize size;

  /// An optional custom minimum size for the button. If null, a default is calculated.
  final Size? minSize;

  /// Whether the button is currently disabled, preventing user interaction.
  final bool isDisabled;

  /// Whether the button is in a loading state.
  /// Typically used to display a progress indicator instead of its label.
  final bool isLoading;

  /// Whether tactile scale feedback is shown while the button is pressed.
  final bool enableScaleEffect;

  /// Scale applied while the button is pressed.
  final double pressedScale;

  /// Whether changes to the button label use a short directional transition.
  final bool enableLabelAnimation;

  /// Whether the button is drawn as raised glass: a frosted backdrop and a
  /// light rim over its fill, via [GtGlassSurface].
  ///
  /// Only [GtIconButton] and [GtRaisedButton] honour it.
  final bool enableGlassEffect;

  /// An optional custom color to override the default background color of the button variant.
  final Color? color;

  /// An optional custom text color to override the default text color of the button.
  final Color? textColor;

  /// An optional custom focus color to override the default focus color of the button.
  final Color? focusColor;

  /// The alignment of the button's content (e.g., text and icons) within the button's bounds.
  final AlignmentGeometry? alignment;

  /// An optional semantic label for the button.
  final String? semanticLabel;

  /// An optional semantic label for the button when in a loading state.
  final String? loadingSemanticLabel;

  /// Optional custom border radius for the button.
  final BorderRadius? cornerRadius;

  /// Creates a [GtButton].
  const GtButton({
    required this.onPressed,
    this.minSize,
    this.size = .large,
    this.color,
    this.isDisabled = false,
    this.isLoading = false,
    this.enableScaleEffect = true,
    this.pressedScale = GtMotion.buttonPressScale,
    this.enableLabelAnimation = true,
    this.enableGlassEffect = false,
    this.textColor,
    this.alignment,
    this.semanticLabel,
    this.loadingSemanticLabel,
    this.cornerRadius,
    this.focusColor,
    super.key,
  }) : assert(pressedScale > 0 && pressedScale <= 1);

  /// The name a screen reader announces for this button, when it differs
  /// from what the button draws.
  ///
  /// While [isLoading], the spinner replaces the drawn text, so this falls
  /// back to the button's name followed by [GtA11yStrings.loading], as in
  /// "Pay, loading", unless [loadingSemanticLabel] is given.
  String? get computedSemanticLabel {
    if (!isLoading) return semanticLabel;
    if (loadingSemanticLabel != null) return loadingSemanticLabel;
    final name = semanticLabel ?? textSemanticLabel;
    if (name == null || name.isEmpty) return GtA11yStrings.loading;
    return '$name, ${GtA11yStrings.loading}';
  }

  /// The text this button draws, used to name it while it is loading.
  ///
  /// Buttons that draw no text, such as icon buttons, leave this null.
  @protected
  String? get textSemanticLabel => null;

  /// Names [content] with [computedSemanticLabel] for screen readers.
  ///
  /// Wrap the content passed to the Material button with this, rather than
  /// the button itself. The label then merges into the button's own node,
  /// which keeps its tap action and enabled state. A [Semantics] that
  /// excludes the whole button would drop both.
  @protected
  Widget semanticContent(Widget content) {
    final label = computedSemanticLabel;
    if (label == null) return content;
    return Semantics(label: label, excludeSemantics: true, child: content);
  }

  /// Returns true if the button is currently in a focused state.
  bool isFocused(Set<WidgetState> states) {
    return states.contains(WidgetState.focused);
  }

  /// Returns true if the button is currently being hovered over by a pointer.
  bool isHovered(Set<WidgetState> states) {
    return states.contains(WidgetState.hovered);
  }

  /// Returns true if the button is currently being pressed down.
  bool isPressed(Set<WidgetState> states) {
    return states.contains(WidgetState.pressed);
  }

  /// Returns true if the button is in any active state (focused, hovered, or pressed).
  bool isActive(Set<WidgetState> states) {
    return isFocused(states) || isHovered(states) || isPressed(states);
  }

  /// Whether this button is drawn shorter than the platform minimum touch
  /// target and therefore needs a [GtTapTarget] around it.
  ///
  /// The smaller sizes are 24, 28, and 32 logical pixels tall against a
  /// platform minimum of 44, and [baseStyle] sets
  /// [MaterialTapTargetSize.shrinkWrap], which switches off the padding
  /// Material would otherwise add. Growing them visually would reshape every
  /// screen that uses them, so subclasses widen the responsive area instead and
  /// leave the painted button alone.
  ///
  /// The wrap must be outermost: hit slop only works for positions the parent
  /// also accepts.
  bool get needsMinimumTapTarget {
    return buttonHeight < GtTapTarget.defaultMinSize.height;
  }

  /// Calculates the required height of the button based on its [size] and the
  /// current device pixel ratio using Go Tech's layout utilities.
  double get buttonHeight {
    return size.value;
  }

  /// Calculates the minimum size constraints for the button.
  Size minimumSize(BuildContext context) {
    final height = buttonHeight;
    final width = minSize?.width;
    return switch (size) {
      .pill => Size(width ?? context.dp(52.px), height),
      .xsmall => Size(width ?? context.dp(67.px), height),
      .small => Size(width ?? context.dp(68.px), height),
      .regular => Size(width ?? context.dp(72.px), height),
      .medium => Size(width ?? context.dp(80.px), height),
      .large => Size(width ?? context.dp(120.px), height),
      .xlarge => Size(width ?? context.dp(160.px), height),
    };
  }

  /// Calculates the maximum size constraints, restricting the height while allowing infinite width.
  Size maximumSize(BuildContext context) {
    final height = buttonHeight;
    return Size(double.infinity, height);
  }

  /// Calculates the internal padding for the button based on its [size].
  EdgeInsetsGeometry padding(BuildContext context) {
    final i = context.insets;
    return switch (size) {
      .pill => i.symmetricDp(horizontal: 6.px),
      .xsmall || .small => i.symmetricDp(horizontal: 10.px),
      .regular => i.symmetricDp(horizontal: 12.px),
      .medium => i.symmetricDp(horizontal: 16.px),
      .large => i.symmetricDp(horizontal: 20.px),
      .xlarge => i.symmetricDp(horizontal: 24.px),
    };
  }

  /// Calculates the internal padding for the button based on its [size].
  BorderRadius borderRadius(BuildContext context) {
    if (cornerRadius case BorderRadius radius) return radius;

    final radius = switch (size) {
      .large || .xlarge || .medium || .regular => 10,
      _ => 6,
    };
    return BorderRadius.circular(context.dp(radius.px));
  }

  /// Generates the base [ButtonStyle] containing the standard size, padding,
  /// and shape constraints for Go Tech buttons.
  ButtonStyle baseStyle(BuildContext context) {
    final height = buttonHeight;
    final minSize = minimumSize(context);
    final maxSize = maximumSize(context);
    final hPadding = padding(context);
    final borderRadii = borderRadius(context);
    final shape = RoundedRectangleBorder(borderRadius: borderRadii);

    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(minSize),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      maximumSize: WidgetStatePropertyAll(maxSize),
      elevation: WidgetStateProperty.all(0),
      shape: WidgetStateProperty.all(shape),
      padding: WidgetStateProperty.all(hPadding),
      alignment: alignment,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
