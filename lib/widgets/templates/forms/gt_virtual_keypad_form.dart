import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A template widget that displays a full-screen virtual keypad form.
///
/// This widget is typically used for PIN entry, passcodes, or amount inputs.
/// It combines a [GtDotFormField] for visual input representation and a
/// [GtKeyPadGrid] for user interaction.
class GtVirtualKeypadForm extends GtStatefulWidget {
  /// The main heading text displayed at the top of the form.
  final String title;

  /// The subtitle text displayed below the title in the default layout.
  final String? _subtitle;

  /// Optional helper text displayed below the input dots.
  final String? helperText;

  /// Optional error text displayed below the input dots. Overrides helper text.
  final String? errorText;

  /// Optional callback invoked when the biometric authentication button is tapped.
  final OnPressed? _onBioAuth;

  /// The glyph drawn on the keypad's biometric key.
  ///
  /// Defaults to [GtIcons.biometricFor] the current platform.
  final IconData? bioIcon;

  /// Controls the text being edited by the virtual keypad.
  final TextEditingController controller;

  /// An optional method that validates the input.
  final OnValidate<String?>? validator;

  /// The avatar image displayed above the user's name in [GtVirtualKeypadForm.withAvatar].
  final AppImageData? _avatar;

  /// Optional initials in avatar widget,
  final String? initials;

  /// An optional question-and-action button displayed below the header/avatar section and above the input dots.
  final GtQuestionTextButton? headerQuestionButton;

  /// The maximum number of characters allowed in the input.
  final int maxLength;

  /// A global key that uniquely identifies the form and allows validation.
  final GlobalKey<FormState> formKey;

  /// Callback invoked when the input text changes.
  final OnChanged<String?>? onChanged;

  /// Callback invoked when the input length reaches [maxLength].
  final OnChanged<String?>? onCompleted;

  /// An optional widget to display at the bottom of the screen (e.g., action buttons).
  final Widget? footer;

  /// An optional trailing action in the app bar (e.g., action buttons).
  final Widget? action;

  /// Whether the dots should be filled with color when inactive.
  final bool fillInactiveDots;

  /// The color used for both the filled active dots and the borders of the inactive dots.
  final Color? color;

  /// The color of the inactive dots
  final Color? inactiveColor;

  /// Whether [errorText] is cleared as soon as the entry changes.
  ///
  /// Defaults to true. Set to false if the caller wants to manage clearing
  /// [errorText] itself.
  final bool clearErrorOnEdit;

  /// Whether the app bar adds a back button when the route can pop.
  ///
  /// Defaults to true. Set to false on screens the user must not leave by
  /// going back, such as a session lock behind a `PopScope(canPop: false)`.
  final bool implyLeading;

  /// Creates a standard virtual keypad form.
  ///
  /// Use this constructor when you need a simple title and subtitle layout
  /// without user avatars or biometric authentication options.
  const GtVirtualKeypadForm({
    super.key,
    required this.title,
    required String subtitle,
    required this.maxLength,
    required this.controller,
    this.helperText,
    this.errorText,
    this.validator,
    required this.formKey,
    this.onChanged,
    this.onCompleted,
    this.footer,
    this.action,
    this.fillInactiveDots = false,
    this.color,
    this.inactiveColor,
    this.clearErrorOnEdit = true,
    this.implyLeading = true,
    OnPressed? onBioAuth,
    this.bioIcon,
  }) : _subtitle = subtitle,
       _onBioAuth = onBioAuth,
       headerQuestionButton = null,
       initials = null,
       _avatar = null;

  /// Creates a virtual keypad form customized for user authentication.
  ///
  /// Displays an [avatar], uses [name] as the user heading, and supports an optional
  /// [headerQuestionButton] (e.g. "Not you? Switch account") as well as an optional
  /// [onBioAuth] callback to enable biometric authentication from the keypad.
  GtVirtualKeypadForm.withAvatar({
    super.key,
    required String name,
    required this.maxLength,
    required this.controller,
    this.helperText,
    this.errorText,
    OnPressed? onBioAuth,
    this.bioIcon,
    AppImageData? avatar,
    this.validator,
    required this.formKey,
    this.onChanged,
    this.onCompleted,
    this.fillInactiveDots = false,
    this.footer,
    this.action,
    this.color,
    this.inactiveColor,
    this.clearErrorOnEdit = true,
    this.implyLeading = true,
    this.headerQuestionButton,
    this.initials,
  }) : _subtitle = null,
       _onBioAuth = onBioAuth,
       title = name,
       _avatar = avatar ?? _defaultAvatar;

  /// The default avatar used if none is provided to [GtVirtualKeypadForm.withAvatar].
  static AppImageData get _defaultAvatar =>
      AppImageData.asset(GtAssetImages.avatar);

  @override
  State<GtVirtualKeypadForm> createState() => _GtVirtualKeypadFormState();

  /// The avatar image data, if this form was created via [GtVirtualKeypadForm.withAvatar].
  AppImageData? get avatar => _avatar;

  /// The subtitle text, if this form was created via the default constructor.
  String? get subtitle => _subtitle;

  /// The biometric authentication callback, if provided.
  OnPressed? get onBioAuth => _onBioAuth;
}

/// The state for [GtVirtualKeypadForm], which clears the error as the code is
/// edited.
class _GtVirtualKeypadFormState extends State<GtVirtualKeypadForm> {
  /// The error shown under the dots, seeded from
  /// [GtVirtualKeypadForm.errorText].
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _errorText = widget.errorText;
    widget.controller.addListener(_clearErrorOnEdit);
  }

  @override
  void didUpdateWidget(GtVirtualKeypadForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != oldWidget.errorText) {
      _errorText = widget.errorText;
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_clearErrorOnEdit);
      widget.controller.addListener(_clearErrorOnEdit);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_clearErrorOnEdit);
    super.dispose();
  }

  /// Clears [_errorText] once the code is edited, when
  /// [GtVirtualKeypadForm.clearErrorOnEdit] is set.
  void _clearErrorOnEdit() {
    if (widget.clearErrorOnEdit && _errorText != null) {
      setState(() => _errorText = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    GtOptionalWidgetPair? trailing;

    if (widget.action != null) {
      trailing = GtOptionalWidgetPair(tail: widget.action);
    }

    return GtForm(
      formKey: widget.formKey,
      child: Scaffold(
        appBar: GtActionAppBar(
          trailing: trailing,
          implyLeading: widget.implyLeading,
        ),
        key: Key("gt-virtual-keypad-form"),
        body: Padding(
          padding: context.insets.defaultAllInsets,
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              if (widget.avatar == null) ...[
                GtPageHeader(
                  title: widget.title.upper,
                  subtitle: widget.subtitle,
                  spacingPx: context.spacing.md,
                ),
                const GtGap.ySection3xl(),
                const GtGap.yBase(),
              ] else ...[
                const GtGap.ySectionSm(),
                GtAvatar(
                  avatar: widget.avatar,
                  size: context.dp(64.px),
                  isUserAvatar: !widget.initials.hasValue,
                  initials: widget.initials,
                ),
                const GtGap.ySectionSm(),
                GtText(
                  widget.title.upper,
                  semanticsLabel: widget.title,
                  headingLevel: 1,
                  style: context.textStyles.h5(heightPx: 24),
                  maxLines: 1,
                  textAlign: .center,
                ),
              ],
              if (widget.headerQuestionButton case Widget qb) ...[
                const GtGap.yMd(),
                qb,
                const GtGap.ySectionXl(),
              ] else
                const GtGap.ySection3xl(),
              GtDotFormField(
                controller: widget.controller,
                length: widget.maxLength,
                errorText: _errorText,
                helperText: widget.helperText,
                validator: widget.validator,
                filled: widget.fillInactiveDots,
                color: widget.color,
                inactiveColor: widget.inactiveColor,
                semanticsLabel: widget.title,
              ),
              Expanded(
                // A footer sits between the keypad and the screen's bottom
                // edge and keeps the home indicator's inset itself, so the
                // keypad does not set it aside a second time.
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: widget.footer != null,
                  child: GtKeyPadGrid(
                    alignment: .bottomCenter,
                    controller: widget.controller,
                    limit: widget.maxLength,
                    onBioAuth: widget.onBioAuth,
                    bioIcon: widget.bioIcon,
                    onChanged: widget.onChanged,
                    onCompleted: widget.onCompleted,
                  ),
                ),
              ),
              if (widget.footer != null)
                SafeArea(top: false, child: widget.footer!),
            ],
          ),
        ),
      ),
    );
  }
}
