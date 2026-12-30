import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A specialized text input field designed specifically for phone numbers.
///
/// This widget automatically applies phone number formatting, uses a phone
/// keyboard, and includes built-in validation for phone numbers. It integrates
/// with a country code selector. By default, it uses [GtInputStyles.phoneInputDecoration].
class GtPhoneField extends GtStatefulWidget {
  /// The controller used to read and manipulate the input text and selected country code.
  final GtInputController<Country>? controller;

  /// Custom visual styling for the input.
  final GtInputDecoration? decoration;

  /// An optional label displayed for the input field.
  final String? label;

  /// An optional hint text displayed when the input field is empty.
  final String? hintText;

  /// Callback invoked whenever the input text changes.
  final OnChanged<String?>? onChange;

  /// How the text should be aligned horizontally. Defaults to [TextAlign.start].
  final TextAlign textAlign;

  /// Whether the input field is interactive and can be modified. Defaults to true.
  final bool isEnabled;

  /// Whether a valid phone number must be entered to pass validation. Defaults to true.
  final bool isRequired;

  /// An optional widget to display when there are no options.
  final Widget? emptyWidget;

  /// An optional widget to display while loading options.
  final Widget? loadingWidget;

  /// An optional widget to display when error occurs when getting options.
  final Widget? errorWidget;

  /// Indicates whether the country code should be displayed.
  final bool showCountryCode;

  /// An optional method that validates the input text.
  final OnValidate<String?>? validator;

  /// Autofill hints for the input field.
  final List<String>? autofillHints;

  /// An optional widget to display at the end of the field.
  /// Defaults to a success check shown once ten digits are entered.
  final Widget? suffix;

  /// When the number is validated without the app calling
  /// [FormState.validate].
  ///
  /// When this or the enclosing [GtForm] sets a mode other than
  /// [AutovalidateMode.disabled], every change to the number marks it as
  /// changed for its [Form] before [onChange] runs, and a new country
  /// re-validates a number already changed. So
  /// [AutovalidateMode.onUserInteraction] shows the error as the number
  /// changes and clears it once the number is valid again. Defaults to
  /// [AutovalidateMode.disabled].
  final AutovalidateMode autovalidateMode;

  /// Creates a new [GtPhoneField].
  const GtPhoneField({
    super.key,
    this.controller,
    this.decoration,
    this.label,
    this.hintText,
    this.onChange,
    this.isRequired = true,
    this.isEnabled = true,
    this.textAlign = .start,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidget,
    this.showCountryCode = true,
    this.validator,
    this.autofillHints = const [AutofillHints.telephoneNumberNational],
    this.suffix,
    this.autovalidateMode = .disabled,
  });
  @override
  State<GtPhoneField> createState() => _GtPhoneFieldState();
}

/// The state for [GtPhoneField].
class _GtPhoneFieldState extends State<GtPhoneField> {
  /// The number and country controller, created locally if none is given.
  late final GtInputController<Country> controller;

  /// The key of the [FormField] that validates the number.
  final _fieldKey = GlobalKey<FormFieldState<GtInputValue<Country>>>();

  /// The number last reported to the [FormField].
  late String _reportedText;

  @override
  void initState() {
    super.initState();
    controller = widget.controller ?? GtInputController<Country>();
    _reportedText = controller.text;
    // Only the number is an edit: the country is also set when the field
    // resolves its default, before the customer has touched anything.
    controller.controller.addListener(_reportChange);
  }

  @override
  void dispose() {
    controller.controller.removeListener(_reportChange);
    if (widget.controller == null) controller.dispose();
    super.dispose();
  }

  /// Reports an edit of the number to the [FormField], which re-validates it
  /// under [AutovalidateMode.onUserInteraction].
  void _reportChange() {
    if (controller.text == _reportedText) return;
    _reportedText = controller.text;
    _fieldKey.currentState?.notifyChanged(controller.value);
  }

  /// Validates [value], or the current text when null, using
  /// [GtPhoneField.validator] or the default phone number check.
  String? _validator([String? value]) {
    if (widget.validator != null) {
      return widget.validator!(value ?? controller.text);
    }
    return AppValidators.phoneValidator(
      value ?? controller.text,
      countryCode: controller.selection?.value.countryCode ?? '',
      isRequired: widget.isRequired,
    );
  }

  @override
  Widget build(BuildContext context) {
    final decor =
        widget.decoration ?? context.inputStyles.phoneInputDecoration();
    final prefix = GenericListener(
      valueListenable: controller.selectionNotifier,
      builder: (country) {
        if (!widget.showCountryCode) return const Offstage();

        return GtText(
          country?.value.countryCode ?? config.countryCode,
          style: decor.hintStyle,
        );
      },
    );
    final suffix = GenericListener(
      valueListenable: controller.controller,
      builder: (value) {
        final chars = value.text.withoutWhiteSpaceAndSpecialChar.length;
        return GtAnimatedFade(
          child1: GtIcon(
            GtIcons.checkBox,
            variant: .success,
            alignment: .centerRight,
          ),
          child2: const Offstage(),
          showFirst: chars >= 10,
        );
      },
    );

    return ListenableBuilder(
      listenable: controller.selectionNotifier,
      child: GtTextField(
        decoration: decor,
        isEnabled: widget.isEnabled,
        label: widget.label,
        hintText: widget.hintText,
        inputFormatters: [AppPhoneNumberFormatter()],
        maxLength: 15,
        controller: controller,
        validator: (value) {
          final error = _validator(value);
          if (error != null) return "";
          return error;
        },
        prefix: widget.showCountryCode ? prefix : null,
        suffix: widget.suffix ?? suffix,
        textAlign: widget.textAlign,
        autoCorrect: false,
        keyboardType: TextInputType.phone,
        onChanged: widget.onChange,
        autofillHints: widget.autofillHints,
        autovalidateMode: widget.autovalidateMode,
      ),
      builder: (context, child) {
        return FormField<GtInputValue<Country>>(
          key: _fieldKey,
          initialValue: controller.value,
          autovalidateMode: widget.autovalidateMode,
          // The number field clears itself on a reset, which is not an edit.
          onReset: () => _reportedText = '',
          validator: (value) => _validator(),
          builder: (state) {
            Widget error = Text.rich(
              maxLines: 1,
              overflow: .ellipsis,
              TextSpan(
                style: decor.errorStyle,
                children: [
                  WidgetSpan(
                    child: RotatedBox(
                      quarterTurns: 2,
                      child: GtIcon(
                        GtIcons.help,
                        variant: .error,
                        size: context.dp(18.px),
                      ),
                    ),
                    alignment: .middle,
                  ),
                  TextSpan(text: " "),
                  TextSpan(text: state.errorText),
                ],
              ),
            );

            if (context.inSkeleton) {
              error = GtBone(child: error);
            }

            return Column(
              spacing: context.spacingBase,
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  spacing: context.spacingBase,
                  children: [
                    if (widget.showCountryCode)
                      GtCountryCodeField(
                        controller: controller,
                        isEnabled: widget.isEnabled,
                      ),
                    Expanded(child: child!),
                  ],
                ),
                if (state.hasError) error,
              ],
            );
          },
        );
      },
    );
  }
}

/// A widget that displays a country flag and allows the user to select a country code.
///
/// This widget is typically used alongside a phone number input field to provide
/// a visual representation of the selected country and a dropdown for changing it.
class GtCountryCodeField extends GtStatefulWidget {
  /// The controller used to read and manipulate the selected country.
  final GtInputController<Country> controller;

  /// An optional widget to display when there are no options.
  final Widget? emptyWidget;

  /// An optional widget to display while loading options.
  final Widget? loadingWidget;

  /// An optional widget to display when error occurs when getting options.
  final Widget? errorWidget;

  /// Indicates whether the country code field is enabled.
  final bool isEnabled;

  /// Creates a new [GtCountryCodeField].
  const GtCountryCodeField({
    super.key,
    required this.controller,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidget,
    this.isEnabled = true,
  });

  @override
  State<GtCountryCodeField> createState() => _GtCountryCodeFieldState();
}

/// The state for [GtCountryCodeField].
class _GtCountryCodeFieldState extends State<GtCountryCodeField>
    with GtBottomSheetMixin {
  /// The pending lookup of the country whose flag is shown.
  late Future<Country> _countryFuture;

  /// The dropdown controller backing the country selection sheet.
  late final GtDropdownInputController<Country> controller;

  /// The country shown when no other can be resolved, which is Nigeria.
  Country get _fallbackCountry {
    return Country(dial: "234", iSO31661Alpha2: "NG", countryName: "Nigeria");
  }

  /// Resolves the selected country, otherwise looks up the configured
  /// country code and stores the match on [GtCountryCodeField.controller].
  Future<Country> get _activeCountry async {
    if (controller.selection?.value != null) {
      return controller.selection!.value;
    }
    final match = await AppCountryUtility.searchCountries(config.countryCode);
    final country = match.tryFirst ?? _fallbackCountry;
    widget.controller.selection = GtDropdownData(
      value: country,
      label: country.displayName,
    );
    return country;
  }

  /// Fetches every country as dropdown data, filterable by dial code or name.
  FutureOr<List<GtDropdownData<Country>>> get _allCountries async {
    final countries = await AppCountryUtility.fetchCountries();
    return countries.mapList(
      (it) => GtDropdownData(
        value: it,
        label: it.displayName,
        filterDelegate: (query) {
          if (!query.hasValue) return true;
          final hasPhoneCode = it.countryCode.includes(query);
          final hasCountryName = it.displayName.includes(query);

          return hasPhoneCode || hasCountryName;
        },
      ),
    );
  }

  @override
  void didUpdateWidget(covariant GtCountryCodeField oldWidget) {
    _countryFuture = _activeCountry;
    super.didUpdateWidget(oldWidget);
  }

  @override
  void initState() {
    super.initState();
    _countryFuture = _activeCountry;
    controller = GtDropdownInputController<Country>(
      selection: widget.controller.selection,
    );
  }

  /// Opens a [GtDropDownModal] for picking a country, unless disabled.
  void _showSheet() {
    if (!widget.isEnabled) return;
    showDraggableSheet(
      context,
      useRootNavigator: false,
      builder: (scrollController) => GtDropDownModal<Country>(
        autoFocus: true,
        scrollController,
        controller: controller,
        options: _allCountries,
        debounceTime: 500.milliseconds,
        emptyWidget: widget.emptyWidget,
        loadingWidget: widget.loadingWidget,
        errorWidget: widget.errorWidget,
        builder: (value, value2) {
          return GtCountrySelectionListTile(
            value.value,
            isSelected: value == value2.selection,
            onSelect: (val) {
              value2.selection = value;
              widget.controller.selection = value as GtDropdownData<Country>?;
              context.maybePop();
            },
            showCountryCode: true,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final decoration = context.inputStyles.phoneCodeDecoration();

    Widget field = Container(
      constraints: decoration.constraints,
      padding: decoration.padding,
      decoration: decoration.decoration,
      alignment: .center,
      child: FutureBuilder(
        future: _countryFuture,
        builder: (context, task) {
          final country = task.data ?? _fallbackCountry;
          final size = context.dp(32.px);

          // The flag is decorative, so the picker is named in words, as in
          // "Country code, Nigeria, +234".
          return Semantics(
            label: GtA11yStrings.countryCode,
            value: '${country.displayName}, ${country.countryCode}',
            child: Row(
              crossAxisAlignment: .center,
              mainAxisAlignment: .center,
              spacing: context.spacingBase,
              mainAxisSize: .min,
              children: [
                GtSvg(
                  country.circleSvgFlagUrl,
                  fit: .cover,
                  width: size,
                  height: size,
                  isDecorative: true,
                ),
                GtIcon(
                  GtIcons.chevronDown,
                  size: context.dp(16.px),
                  variant: .soft,
                ),
              ],
            ),
          );
        },
      ),
    );

    if (context.inSkeleton) {
      field = GtBone(
        borderRadius: decoration.decoration.borderRadius,
        child: field,
      );
    }

    return GtDisabledOverlay(
      !widget.isEnabled,
      child: GtInkWell(
        role: .button,
        borderRadius: context.borderRadiusXl,
        hapticFeedbackType: .medium,
        onTap: _showSheet,
        child: field,
      ),
    );
  }
}
