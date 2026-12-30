import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

/// A grid-based virtual keypad widget for numeric input.
///
/// This widget displays a standard numeric keypad (0-9) along with a backspace
/// button and an optional biometric authentication button. It is commonly used
/// for PIN entry, passcodes, or entering monetary amounts.
class GtKeyPadGrid extends GtStatefulWidget {
  /// Controls the text being edited by the keypad.
  final TextEditingController controller;

  /// Optional callback triggered when the biometric authentication button is pressed.
  ///
  /// If this is null, the biometric button in the grid will be hidden.
  final OnPressed? onBioAuth;

  /// The glyph drawn on the biometric key.
  ///
  /// Defaults to [GtIcons.biometricFor] the current platform: Face ID on iOS,
  /// a fingerprint elsewhere. Pass one to follow the device's actual sensor.
  final IconData? bioIcon;

  /// The maximum number of characters allowed in the input.
  final int limit;

  /// The alignment of the grid within its parent. Defaults to [Alignment.center].
  final AlignmentGeometry alignment;

  /// Callback invoked whenever the input text changes.
  final OnChanged<String>? onChanged;

  /// Callback invoked when the input length reaches the specified [limit].
  final OnChanged<String>? onCompleted;

  /// Whether keys scale down while pressed.
  final bool enableScaleEffect;

  /// Scale applied to a key while it is pressed.
  final double pressedScale;

  /// Haptic feedback used for numeric keys.
  final HapticFeedbackType keyHapticFeedbackType;

  /// Haptic feedback used for delete and biometric keys.
  final HapticFeedbackType actionHapticFeedbackType;

  /// The name a screen reader announces for the delete key.
  ///
  /// Defaults to [MaterialLocalizations.deleteButtonTooltip], which the app
  /// localises, as in "Delete".
  final String? deleteSemanticsLabel;

  /// The name a screen reader announces for the biometric key.
  ///
  /// Defaults to [GtA11yStrings.biometrics], "Use biometrics". Pass one that
  /// names the sensor, such as "Use Face ID".
  final String? bioSemanticsLabel;

  /// Creates a [GtKeyPadGrid].
  const GtKeyPadGrid({
    required this.controller,
    required this.limit,
    this.onBioAuth,
    this.bioIcon,
    this.alignment = Alignment.center,
    super.key,
    this.onChanged,
    this.onCompleted,
    this.enableScaleEffect = true,
    this.pressedScale = GtMotion.buttonPressScale,
    this.keyHapticFeedbackType = .light,
    this.actionHapticFeedbackType = .medium,
    this.deleteSemanticsLabel,
    this.bioSemanticsLabel,
  }) : assert(pressedScale > 0 && pressedScale <= 1);

  @override
  State<StatefulWidget> createState() => _GtKeyPadGridState();
}

/// The state for [GtKeyPadGrid], which writes key presses into the controller
/// and reports the input as it changes.
class _GtKeyPadGridState extends State<GtKeyPadGrid> {
  /// Shorthand for [GtKeyPadGrid.controller].
  TextEditingController get controller => widget.controller;

  /// Shorthand for [GtKeyPadGrid.onBioAuth].
  OnPressed? get onBioAuth => widget.onBioAuth;

  /// Shorthand for [GtKeyPadGrid.limit].
  int get limit => widget.limit;

  /// Shorthand for [GtKeyPadGrid.alignment].
  AlignmentGeometry get alignment => widget.alignment;

  /// Shorthand for [GtKeyPadGrid.onChanged].
  OnChanged<String>? get onChanged => widget.onChanged;

  /// Shorthand for [GtKeyPadGrid.onCompleted].
  OnChanged<String>? get onCompleted => widget.onCompleted;

  @override
  void initState() {
    super.initState();
    controller.addListener(_listener);
  }

  /// Applies the pressed key: the delete key removes the last character, any
  /// other key appends [char] while the input is under [limit].
  void _updateValue(String char) {
    AppHelpers.updateValue(char, controller, limit: limit);
  }

  /// Reports the text to [onChanged] on every edit, and to [onCompleted] once
  /// it reaches [limit].
  void _listener() {
    onChanged?.call(controller.text);
    if (controller.text.length < limit) return;
    onCompleted?.call(controller.text);
  }

  @override
  void dispose() {
    controller.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        key: const PageStorageKey("app-key-pad"),
        alignment: alignment,
        // The table cannot shrink, so on a screen too short for it (an
        // iPhone Duo's outer screen, or large text) it painted over whatever
        // follows, such as a form's "Forgot passcode?" footer. It keeps its
        // width and scales down to the height it is given, never up.
        child: LayoutBuilder(
          builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
              child: _table,
            ),
          ),
        ),
      ),
    );
  }

  Widget get _table => Table(
    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
    children: [
      for (final (index, keyRow) in GtKeyCellData.values.indexed) ...[
        TableRow(
          children: List.generate(
            keyRow.length,
            (index) => GtKeyCell(
              data: keyRow[index],
              onSelected: _updateValue,
              onBioAuth: onBioAuth,
              bioIcon: widget.bioIcon,
              enableScaleEffect: widget.enableScaleEffect,
              pressedScale: widget.pressedScale,
              keyHapticFeedbackType: widget.keyHapticFeedbackType,
              actionHapticFeedbackType: widget.actionHapticFeedbackType,
              deleteSemanticsLabel: widget.deleteSemanticsLabel,
              bioSemanticsLabel: widget.bioSemanticsLabel,
            ),
          ),
        ),
        if (index < GtKeyCellData.values.length - 1)
          TableRow(children: GtGap.yLg() * 3),
      ],
    ],
  );
}

/// A single key cell within the [GtKeyPadGrid].
///
/// Displays either a text value (e.g., numbers) or an icon (e.g., backspace, biometrics).
class GtKeyCell extends GtStatelessWidget {
  /// The data representing this key's value and optional icon.
  final GtKeyCellData data;

  /// Callback invoked with the key's string value when it is tapped.
  final OnChanged<String> onSelected;

  /// Callback invoked when a biometric key is tapped.
  final OnPressed? onBioAuth;

  /// The glyph drawn on the biometric key.
  ///
  /// Defaults to [GtIcons.biometricFor] the current platform.
  final IconData? bioIcon;

  /// Whether the key scales down while pressed.
  final bool enableScaleEffect;

  /// Scale applied while the key is pressed.
  final double pressedScale;

  /// Haptic feedback used for numeric keys.
  final HapticFeedbackType keyHapticFeedbackType;

  /// Haptic feedback used for delete and biometric keys.
  final HapticFeedbackType actionHapticFeedbackType;

  /// The name a screen reader announces for the delete key.
  ///
  /// Defaults to [MaterialLocalizations.deleteButtonTooltip], which the app
  /// localises, as in "Delete".
  final String? deleteSemanticsLabel;

  /// The name a screen reader announces for the biometric key.
  ///
  /// Defaults to [GtA11yStrings.biometrics], "Use biometrics". Pass one that
  /// names the sensor, such as "Use Face ID".
  final String? bioSemanticsLabel;

  /// Creates a [GtKeyCell].
  const GtKeyCell({
    required this.data,
    required this.onSelected,
    this.onBioAuth,
    this.bioIcon,
    this.enableScaleEffect = true,
    this.pressedScale = GtMotion.buttonPressScale,
    this.keyHapticFeedbackType = .light,
    this.actionHapticFeedbackType = .medium,
    this.deleteSemanticsLabel,
    this.bioSemanticsLabel,
    super.key,
  }) : assert(pressedScale > 0 && pressedScale <= 1);

  @override
  Widget build(BuildContext context) {
    if (data.value == "bio" && onBioAuth == null) {
      return const Offstage();
    }

    final padding = context.insets.symmetricDp(
      vertical: 12.px,
      horizontal: 14.px,
    );

    Widget child = GtText(
      data.value,
      style: context.textStyles.h4(),
      textAlign: TextAlign.center,
    );

    if (data.value == "bio" && onBioAuth != null) {
      final icon = bioIcon ?? GtIcons.biometricFor(Theme.of(context).platform);
      child = GtIcon(
        icon,
        size: 32,
        variant: .soft,
        semanticsLabel: bioSemanticsLabel ?? GtA11yStrings.biometrics,
      );
    }

    if (data.value == 'x') {
      child = GtIcon(
        data.icon ?? GtIcons.delete,
        size: 32,
        variant: .soft,
        semanticsLabel: deleteSemanticsLabel ?? GtA11yStrings.delete(context),
      );
    }

    final key = TableRowInkWell(
      overlayColor: WidgetStatePropertyAll(context.palette.primary.alpha10),
      onTap: () {
        final isAction = data.value == 'x' || data.value == 'bio';
        triggerHaptic(
          isAction ? actionHapticFeedbackType : keyHapticFeedbackType,
        );
        if (data.value == "bio") return onBioAuth?.call();

        onSelected(data.value);
      },
      child: GtPressable(
        enabled: enableScaleEffect,
        pressedScale: pressedScale,
        child: Padding(padding: padding, child: child),
      ),
    );

    // One stop per key, announced as a button with its digit or name.
    return MergeSemantics(child: Semantics(button: true, child: key));
  }
}
