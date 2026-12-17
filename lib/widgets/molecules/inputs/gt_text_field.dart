import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A highly customizable, stateful text input field for the Go Tech design system.
///
/// This widget wraps Flutter's native [TextField] within a [FormField] to provide
/// seamless validation, error handling, and specialized styling via [GtInputDecoration].
///
/// {@category Molecules}
class GtTextField<T> extends GtStatefulWidget {
  /// An optional controller to manage the text editing state and focus.
  final GtInputController? controller;

  /// Whether the text field is interactive.
  final bool isEnabled;

  /// The type of action button to use for the keyboard.
  final TextInputAction? textInputAction;

  /// The visual styling configuration for this text field.
  final GtInputDecoration? decoration;

  /// Configures how the platform keyboard will select an uppercase or lowercase keyboard.
  final TextCapitalization? textCapitalization;

  /// Optional text that describes the input field.
  final String? label;

  /// Text that suggests what sort of input the field accepts.
  final String? hintText;

  /// Whether to hide the text being edited (e.g., for passwords).
  final bool obscureText;

  /// Whether this text field should focus itself if nothing else is already focused.
  final bool autoFocus;

  /// Whether to enable auto-correction.
  final bool autoCorrect;

  /// Optional text displayed below the input field to guide the user.
  final String? helperText;

  /// Optional widget to display after the input field's text.
  final Widget? suffix;

  /// Optional widget to display before the input field's text.
  final Widget? prefix;

  /// An optional method that validates the input text.
  final OnValidate<String?>? validator;

  /// The type of information for which to optimize the text input control.
  final TextInputType? keyboardType;

  /// Optional input formatters that format the text being edited.
  final List<TextInputFormatter>? inputFormatters;

  /// The maximum number of lines the text field can occupy.
  final int? maxLines;

  /// The minimum number of lines the text field should occupy.
  ///
  /// Always 1 on the default constructor. [GtTextField.multiline] takes it, so
  /// a note box can open several lines tall before anything is typed; the
  /// height then follows the text style and the customer's text scale.
  final int? minLines;

  /// The maximum number of characters the text field can accept.
  final int? maxLength;

  /// Called when the user changes the text in the field.
  final OnChanged<String?>? onChanged;

  /// Called when the user indicates that they are done editing the text in the field.
  final OnChanged<String?>? onFieldSubmitted;

  /// How the text should be aligned horizontally.
  final TextAlign? textAlign;

  /// Whether the text input itself is hidden from screen readers.
  ///
  /// Picker fields set this. They draw a read-only field inside a button that
  /// already announces the name and value, so the input would be a second,
  /// misleading stop. The helper and error text below still read.
  final bool excludeInputSemantics;

  /// The name a screen reader announces for the field.
  ///
  /// Defaults to [label]. Set it when the label alone doesn't say what the
  /// field is for, such as two amount fields on one screen.
  final String? semanticsLabel;

  /// Used to enable/disable this form field's auto validation and update its error text.
  ///
  /// When this or the enclosing [GtForm] sets a mode other than
  /// [AutovalidateMode.disabled], every change to the text, typed or set on
  /// [controller], marks the field as changed for its [Form] before
  /// [onChanged] runs. So [AutovalidateMode.onUserInteraction] shows errors
  /// as the text changes and clears them once it is valid again. While both
  /// are disabled, edits are not reported and [GtForm.onChanged] does not
  /// fire.
  final AutovalidateMode? autovalidateMode;

  /// A list of strings that helps the autofill service identify the type of this text input.
  final List<String>? autofillHints;

  /// Optional controller for explicitly triggering validation shake feedback.
  ///
  /// This is intentionally caller-driven so routine validation while typing
  /// does not produce distracting motion.
  final GtSpringShakeController? shakeController;

  /// Whether the text shrinks to fit the field's width instead of scrolling.
  ///
  /// When the value is wider than the input, its font size and letter
  /// spacing scale down together until it fits, so the whole value, such as
  /// a large amount, stays in view. A value that fits keeps the decoration's
  /// text style. Always false on [GtTextField.multiline], whose text wraps.
  final bool scaleToFit;

  /// Creates a standard [GtTextField].
  const GtTextField({
    super.key,
    this.semanticsLabel,
    this.excludeInputSemantics = false,
    this.decoration,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization,
    this.controller,
    this.isEnabled = true,
    this.autoFocus = false,
    this.autoCorrect = true,
    this.inputFormatters,
    this.label,
    this.hintText,
    this.helperText,
    this.textAlign = TextAlign.left,
    this.maxLength,
    this.onChanged,
    this.obscureText = false,
    this.suffix,
    this.prefix,
    this.validator,
    this.keyboardType,
    this.onFieldSubmitted,
    this.autofillHints,
    this.shakeController,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.scaleToFit = false,
  }) : minLines = 1,
       maxLines = 1;

  /// Creates a [GtTextField] optimized for multiline input.
  ///
  /// Sets the [keyboardType] to [TextInputType.multiline]. The field opens
  /// [minLines] tall, one line by default, and grows with the text up to
  /// [maxLines], or without limit when that is null.
  const GtTextField.multiline({
    super.key,
    this.semanticsLabel,
    this.excludeInputSemantics = false,
    this.decoration,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization,
    this.controller,
    this.isEnabled = true,
    this.autoFocus = false,
    this.autoCorrect = true,
    this.inputFormatters,
    this.label,
    this.hintText,
    this.helperText,
    this.textAlign = TextAlign.left,
    this.maxLength,
    this.onChanged,
    this.obscureText = false,
    this.suffix,
    this.prefix,
    this.validator,
    this.onFieldSubmitted,
    this.autofillHints,
    this.shakeController,
    this.maxLines,
    int this.minLines = 1,
    this.autovalidateMode = AutovalidateMode.disabled,
  }) : keyboardType = TextInputType.multiline,
       scaleToFit = false,
       assert(minLines > 0, 'minLines must be at least 1'),
       assert(
         maxLines == null || maxLines >= minLines,
         'maxLines must not be less than minLines',
       );

  @override
  State<GtTextField> createState() => _GtTextFieldState();
}

/// The state for [GtTextField].
class _GtTextFieldState extends State<GtTextField>
    with WidgetsBindingObserver, AppTaskMixin {
  /// The input controller in use, either [GtTextField.controller] or one
  /// owned by this state.
  late final GtInputController controller;

  /// The key of the [FormField] that validates [controller].
  final _fieldKey = GlobalKey<FormFieldState<TextEditingController>>();

  /// The text last reported to the [FormField], so cursor and focus changes,
  /// which also notify [_ctrl], are not reported as edits.
  late String _reportedText;

  @override
  void initState() {
    super.initState();
    controller = widget.controller ?? GtInputController();
    _reportedText = _ctrl.text;
    _ctrl.addListener(_reportChange);
  }

  /// Reports an edit of [_ctrl] to the [FormField], which re-validates it
  /// under [AutovalidateMode.onUserInteraction].
  void _reportChange() {
    if (_ctrl.text == _reportedText) return;
    _reportedText = _ctrl.text;
    _fieldKey.currentState?.notifyChanged(_ctrl);
  }

  /// The focus node of [controller].
  FocusNode get _inputFocus => controller.focusNode;

  /// The text editing controller of [controller].
  TextEditingController get _ctrl => controller.controller;

  /// The decoration passed to the widget, if any.
  GtInputDecoration? get _decoration => widget.decoration;

  @override
  void dispose() {
    _ctrl.removeListener(_reportChange);
    if (widget.controller == null) controller.dispose();
    super.dispose();
  }

  /// Resolves the appropriate [BoxDecoration] based on the current input state.
  BoxDecoration resolveDecoration(
    BuildContext context,
    FormFieldState formState,
  ) {
    final decor = _decoration ?? context.inputStyles.defaultDecoration();
    final hasFocus = _inputFocus.hasFocus;
    if (!widget.isEnabled) return decor.disabledDecoration;
    if (formState.hasError) {
      return hasFocus ? decor.focusedErrorDecoration : decor.errorDecoration;
    }
    return hasFocus ? decor.focusedDecoration : decor.decoration;
  }

  @override
  Widget build(BuildContext context) {
    final decoration = _decoration ?? context.inputStyles.defaultDecoration();
    final style = decoration.textStyle;
    final hintStyle = decoration.hintStyle;
    final labelStyle = decoration.labelStyle ?? hintStyle;
    final helperStyle = decoration.helperStyle ?? hintStyle;
    final errorStyle =
        decoration.errorStyle ??
        helperStyle.copyWith(color: context.palette.error.base);

    return ListenableBuilder(
      listenable: Listenable.merge([_ctrl, _inputFocus]),
      builder: (context, child) {
        return FormField<TextEditingController>(
          key: _fieldKey,
          initialValue: _ctrl,
          validator: (value) {
            return widget.validator?.call(value?.text);
          },
          enabled: widget.isEnabled,
          onSaved: (newValue) {
            return widget.onFieldSubmitted?.call(newValue?.text);
          },
          onReset: () {
            // A reset leaves the field untouched, so clearing it is not an
            // edit to report.
            _reportedText = '';
            _ctrl.clear();
          },
          autovalidateMode: widget.autovalidateMode,
          builder: (formState) {
            final decor = resolveDecoration(context, formState);
            final hasError = formState.hasError;
            final style = hasError ? errorStyle : helperStyle;
            final helpText = hasError ? formState.errorText : widget.helperText;
            final maxLines = hasError
                ? decoration.errorMaxLines
                : decoration.helperMaxLines;

            Widget field = _GtTextFieldLayout(
              hasError: hasError,
              decoration: decoration,
              activeDecoration: decor,
              helperText: helpText,
              helperStyle: style,
              focused: _inputFocus.hasFocus || _ctrl.hasValue,
              maxLines: maxLines,
              multiline: widget.keyboardType == .multiline,
              textAlign: widget.textAlign,
              prefix: widget.prefix,
              suffix: widget.suffix,
              labelStyle: labelStyle,
              labelText: widget.label,
              child: child!,
            );

            if (widget.shakeController != null) {
              field = GtSpringShake(
                controller: widget.shakeController!,
                child: field,
              );
            }

            return GestureDetector(
              onTap: () => context.requestFocus(_inputFocus),
              behavior: .translucent,
              // A convenience for pointer users that widens the focus area.
              // The field itself is the control, so this must not appear as
              // a second tappable thing beside it.
              excludeFromSemantics: true,
              child: field,
            );
          },
        );
      },
      child: _GtScaleToFit(
        isEnabled: widget.scaleToFit,
        controller: _ctrl,
        style: style,
        builder: (context, fittedStyle) {
          // The field is named here, not by the visible label, so the name
          // merges into the text field's own node. When no hint is given the
          // hint already reads the label, so naming it again would read it
          // twice.
          final semanticsLabel =
              widget.semanticsLabel ??
              (widget.hintText == null ? null : widget.label);
          final field = TextField(
            autocorrect: widget.autoCorrect,
            autofocus: widget.autoFocus,
            textDirection: .ltr,
            showCursor: true,
            textAlign: widget.textAlign ?? .left,
            focusNode: _inputFocus,
            textInputAction: widget.textInputAction ?? .done,
            textCapitalization: widget.textCapitalization ?? .none,
            style: fittedStyle,
            maxLength: widget.maxLength,
            controller: _ctrl,
            enabled: widget.isEnabled,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType ?? .text,
            inputFormatters: widget.inputFormatters,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            scrollPadding: .zero,
            onChanged: widget.onChanged,
            autofillHints: widget.autofillHints,
            decoration: context.inputStyles
                .inputStyle(hintMaxLines: decoration.hintMaxLines)
                .copyWith(
                  hintStyle: hintStyle,
                  floatingLabelStyle: hintStyle,
                  hintText: widget.hintText ?? widget.label,
                  counter: const SizedBox.shrink(),
                  enabled: widget.isEnabled,
                ),
          );
          if (widget.excludeInputSemantics) {
            return ExcludeSemantics(child: field);
          }
          if (semanticsLabel == null) return field;
          return Semantics(label: semanticsLabel, child: field);
        },
      ),
    );
  }
}

/// A private widget that shrinks [style] until [controller]'s text fits the
/// width it is laid out in, then builds the input with that style.
///
/// When [isEnabled] is false, [builder] gets [style] unchanged and no layout
/// or measuring is added.
class _GtScaleToFit extends GtStatelessWidget {
  /// The width a [TextField] keeps beside its text for the caret: a 1px gap
  /// plus the default 2px cursor.
  static const double _caretMargin = 3;

  /// Whether the text shrinks to fit.
  final bool isEnabled;

  /// The controller whose text is measured.
  final TextEditingController controller;

  /// The style the text is drawn in when it fits.
  final TextStyle style;

  /// Builds the input with the style the text fits in.
  final Widget Function(BuildContext context, TextStyle style) builder;

  /// Creates a [_GtScaleToFit].
  const _GtScaleToFit({
    required this.isEnabled,
    required this.controller,
    required this.style,
    required this.builder,
  });

  /// [style] scaled down so the text fits [maxWidth], or [style] itself when
  /// it already fits.
  ///
  /// Font size and letter spacing scale together, so the text's width
  /// scales in step with them.
  TextStyle _fittedStyle(BuildContext context, double maxWidth) {
    final fontSize = style.fontSize;
    if (fontSize == null || !controller.text.hasValue) return style;

    TextStyle measured = style;
    if (MediaQuery.boldTextOf(context)) {
      measured = style.merge(const TextStyle(fontWeight: .bold));
    }
    final fit = GtTextFit(
      style: measured,
      textDirection: .ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    final width = fit.sizeOf(controller.text).width;
    fit.dispose();

    final room = maxWidth - _caretMargin;
    if (width <= room) return style;

    final scale = room / width;
    return style.copyWith(
      fontSize: fontSize * scale,
      letterSpacing: switch (style.letterSpacing) {
        double spacing => spacing * scale,
        _ => null,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isEnabled) return builder(context, style);

    return LayoutBuilder(
      builder: (context, constraints) {
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final fitted = _fittedStyle(context, constraints.maxWidth);
            return builder(context, fitted);
          },
        );
      },
    );
  }
}

/// An internal layout widget that structures the input container and its helper/error text.
class _GtTextFieldLayout extends GtStatelessWidget {
  /// The input decoration supplying the constraints, padding and size.
  final GtInputDecoration decoration;

  /// The box decoration for the field's current state.
  final BoxDecoration activeDecoration;

  /// The helper or error text shown beneath the field.
  final String? helperText;

  /// The style of [helperText].
  final TextStyle helperStyle;

  /// Whether the field is showing an error.
  final bool hasError;

  /// The label shown above the input while it is focused or filled.
  final String? labelText;

  /// The style of [labelText].
  final TextStyle? labelStyle;

  /// The maximum number of lines [helperText] can occupy.
  final int maxLines;

  /// How [helperText] is aligned horizontally.
  final TextAlign? textAlign;

  /// An optional widget displayed before the input.
  final Widget? prefix;

  /// An optional widget displayed after the input.
  final Widget? suffix;

  /// The text input itself.
  final Widget child;

  /// Whether the field is focused or holds a value, which reveals [labelText].
  final bool focused;

  /// Whether the field grows vertically for multiline input.
  final bool multiline;

  /// Creates a [_GtTextFieldLayout].
  const _GtTextFieldLayout({
    required this.decoration,
    required this.activeDecoration,
    required this.helperText,
    required this.helperStyle,
    required this.hasError,
    required this.maxLines,
    required this.textAlign,
    required this.prefix,
    required this.suffix,
    required this.child,
    required this.focused,
    required this.labelStyle,
    required this.labelText,
    required this.multiline,
  });

  @override
  Widget build(BuildContext context) {
    final constraints = multiline
        ? decoration.multilineConstraints
        : decoration.constraints;
    final duration = GtMotion.adaptiveDuration(context, GtMotion.normal);

    Widget field = AnimatedContainer(
      duration: duration,
      curve: Curves.easeInOutCubic,
      constraints: constraints,
      padding: decoration.padding,
      height: multiline ? null : decoration.size.height,
      decoration: activeDecoration,
      alignment: .center,
      clipBehavior: .hardEdge,
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisAlignment: .center,
        spacing: context.spacingSm,
        mainAxisSize: .min,
        children: [
          // The text field itself carries the label for screen readers.
          if (focused && labelText.hasValue)
            Flexible(
              child: ExcludeSemantics(
                child: GtText(
                  labelText,
                  style: labelStyle,
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
              ),
            ),
          Row(
            spacing: context.spacingBase,
            mainAxisAlignment: .start,
            crossAxisAlignment: .center,
            children: [
              ?prefix,
              Expanded(child: child),
              ?suffix,
            ],
          ),
        ],
      ),
    );

    if (context.inSkeleton) {
      field = GtBone(borderRadius: activeDecoration.borderRadius, child: field);
    }

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        RepaintBoundary(child: field),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _GtTextFieldSupportingText(
              key: ValueKey((hasError, helperText)),
              helperText: helperText,
              helperStyle: helperStyle,
              hasError: hasError,
              textAlign: textAlign,
              maxLines: maxLines,
            ),
          ),
        ),
      ],
    );
  }
}

/// A private widget that shows the helper or error text beneath a [GtTextField].
class _GtTextFieldSupportingText extends GtStatelessWidget {
  /// The helper or error text to show; nothing renders when it is empty.
  final String? helperText;

  /// The style of [helperText].
  final TextStyle helperStyle;

  /// Whether [helperText] is an error, announced as a live region.
  final bool hasError;

  /// How [helperText] is aligned horizontally.
  final TextAlign? textAlign;

  /// The maximum number of lines [helperText] can occupy.
  final int maxLines;

  /// Creates a [_GtTextFieldSupportingText].
  const _GtTextFieldSupportingText({
    super.key,
    required this.helperText,
    required this.helperStyle,
    required this.hasError,
    required this.textAlign,
    required this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    if (!helperText.hasValue) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        const GtGap.yBase(),
        Semantics(
          liveRegion: hasError,
          child: GtText(
            helperText,
            style: helperStyle,
            textAlign: textAlign,
            maxLines: maxLines,
          ),
        ),
      ],
    );
  }
}
