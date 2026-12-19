import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A specialized compound input field designed for money transfer screens.
///
/// This widget creates a cohesive visual block containing the sender's details,
/// a stylized amount input field, the recipient's details, and an optional
/// note field. It handles basic balance validation and custom visual styling natively.
class GtTransferField extends GtStatefulWidget {
  /// The controller used to read and manipulate the transfer amount input.
  final GtInputController amountController;

  /// The controller used to read and manipulate the note or description input.
  ///
  /// The note is a narration: typing and pasting keep to
  /// [AppNarrationFormatter]'s characters and
  /// [AppNarrationFormatter.maxLength] characters.
  final GtInputController noteController;

  /// The controller that manages the category of the transfer.
  ///
  /// Seed it with a stored category to show that category when the field
  /// opens. The caller owns it and disposes it; when null, the category field
  /// creates and disposes its own.
  final GtTransactionCategoryController? categoryController;

  /// The hint text displayed inside the note input field.
  final String noteHint;

  /// Callback invoked whenever the amount changes.
  final OnChanged<String?>? onAmountChanged;

  /// Callback invoked whenever the note changes.
  final OnChanged<String?>? onNoteChanged;

  /// Callback invoked whenever the category changes.
  final OnChanged<GtTransactionCategory?>? onCategoryChanged;

  /// Whether the transfer field is interactive and can be modified. Defaults to true.
  ///
  /// This covers the amount and, unless [isNoteEnabled] is set, the note.
  final bool isEnabled;

  /// Whether the note input is interactive and can be modified.
  ///
  /// Set it to keep the note editable while [isEnabled] locks the amount,
  /// such as on a fixed price. When null, the note follows [isEnabled].
  final bool? isNoteEnabled;

  /// The minimum allowable amount for the transfer.
  final num? min;

  /// The maximum allowable amount for the transfer.
  ///
  /// When set, this is the ceiling even if it is above the validated
  /// participant's balance, such as a balance plus overdraft headroom. When
  /// null, the amount is capped at that balance.
  final num? max;

  /// The icon to display between the two participants.
  final Widget? middleIcon;

  /// The first participant in the transfer.
  final GtTransferParticipantData firstParticipant;

  /// The second participant in the transfer.
  final GtTransferParticipantData secondParticipant;

  /// When the amount is validated without the app calling
  /// [FormState.validate].
  ///
  /// When this or the enclosing [GtForm] sets a mode other than
  /// [AutovalidateMode.disabled], every change to the amount marks it as
  /// changed for its [Form] before [onAmountChanged] runs. So
  /// [AutovalidateMode.onUserInteraction] shows the error as the amount
  /// changes and clears it once the amount is valid again. Defaults to
  /// [AutovalidateMode.disabled].
  final AutovalidateMode autovalidateMode;

  /// Creates a new [GtTransferField].
  const GtTransferField({
    super.key,
    required this.amountController,
    required this.noteController,
    required this.firstParticipant,
    required this.secondParticipant,
    required this.noteHint,
    this.categoryController,
    this.onAmountChanged,
    this.onNoteChanged,
    this.onCategoryChanged,
    this.isEnabled = true,
    this.isNoteEnabled,
    this.max,
    this.min,
    this.middleIcon,
    this.autovalidateMode = .disabled,
  });

  @override
  State<GtTransferField> createState() => _GtTransferFieldState();
}

/// The state for [GtTransferField].
class _GtTransferFieldState extends State<GtTransferField> {
  /// The key of the [FormField] that validates the amount.
  final _fieldKey = GlobalKey<FormFieldState<TextEditingController>>();

  /// The amount last reported to the [FormField].
  late String _reportedAmount;

  /// The text controller of [GtTransferField.amountController].
  TextEditingController get _amountCtrl => widget.amountController.controller;

  @override
  void initState() {
    super.initState();
    _reportedAmount = _amountCtrl.text;
    _amountCtrl.addListener(_reportChange);
  }

  @override
  void didUpdateWidget(covariant GtTransferField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCtrl = oldWidget.amountController.controller;
    if (oldCtrl == _amountCtrl) return;
    oldCtrl.removeListener(_reportChange);
    _reportedAmount = _amountCtrl.text;
    _amountCtrl.addListener(_reportChange);
  }

  @override
  void dispose() {
    _amountCtrl.removeListener(_reportChange);
    super.dispose();
  }

  /// Reports an edit of the amount to the [FormField], which re-validates it
  /// under [AutovalidateMode.onUserInteraction].
  void _reportChange() {
    if (_amountCtrl.text == _reportedAmount) return;
    _reportedAmount = _amountCtrl.text;
    _fieldKey.currentState?.notifyChanged(_amountCtrl);
  }

  /// The balance of the participant being validated, or zero if neither is.
  double get balance {
    final first = widget.firstParticipant;
    final second = widget.secondParticipant;
    double? value;

    if (first.validate) value = first.balance;
    if (second.validate) value = second.balance;

    return value ?? 0;
  }

  /// Whether either participant asks for the amount to be validated.
  bool get isValidated {
    return widget.firstParticipant.validate ||
        widget.secondParticipant.validate;
  }

  /// Whether the participant being validated masks its balance.
  bool get isBalanceObscured {
    final first = widget.firstParticipant;
    final second = widget.secondParticipant;
    if (second.validate) return second.obscureBalance;
    return first.validate && first.obscureBalance;
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.firstParticipant;
    final second = widget.secondParticipant;
    final separator = GtSvg(
      GtVectors.trendDown,
      width: context.dp(20.px),
      isDecorative: true,
    );

    return FormField<TextEditingController>(
      key: _fieldKey,
      initialValue: _amountCtrl,
      autovalidateMode: widget.autovalidateMode,
      // The amount field clears itself on a reset, which is not an edit.
      onReset: () => _reportedAmount = '',
      validator: (text) {
        if (!isValidated) return null;
        if (widget.max == null && isBalanceObscured) {
          // The balance is the ceiling here. Checking it on its own reports
          // insufficient funds rather than quoting the masked balance.
          return AppValidators.balanceValidator(text?.text, balance: balance) ??
              AppValidators.amountValidator(text?.text, minAmount: widget.min);
        }
        if (widget.min != null || widget.max != null) {
          return AppValidators.amountValidator(
            text?.text,
            minAmount: widget.min,
            maxAmount: widget.max ?? balance,
          );
        }
        return AppValidators.balanceValidator(
          widget.amountController.text,
          balance: balance,
        );
      },
      builder: (field) {
        GtInputDecoration decoration = context.inputStyles.transferInputStyle();
        String? footer;
        TextStyle? subStyle;

        if (field.hasError) {
          footer = field.errorText;
          subStyle = decoration.errorStyle;
          decoration = decoration.copyWith(
            textStyle: decoration.textStyle.copyWith(
              color: context.palette.error.base,
            ),
          );
        }

        final textField = GtTextField(
          key: PageStorageKey("$balance-${first.label}-${second.label}"),
          decoration: decoration,
          isEnabled: widget.isEnabled,
          hintText: "0.00",
          inputFormatters: [AppAmountFormatter()],
          controller: widget.amountController,
          textAlign: .end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: widget.onAmountChanged,
          autofillHints: const [AutofillHints.transactionAmount],
          autoCorrect: false,
          scaleToFit: true,
        );

        return Column(
          crossAxisAlignment: .stretch,
          children: [
            GtCard(
              padding: context.insets.symmetricDp(
                vertical: 16.px,
                horizontal: 12.px,
              ),
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .stretch,
                children: [
                  _GtTransferParticipantWidget(
                    key: ValueKey(first.label),
                    data: first,
                    footerSuffix: first.validate ? footer : null,
                    footerStyle: first.validate ? subStyle : null,
                    crossAxisAlignment: .start,
                  ),
                  const GtGap.yBase(),
                  Row(
                    spacing: context.spacingSectionSm,
                    children: [
                      GtSizedBox(
                        height: 90,
                        width: 20,
                        child: FractionalTranslation(
                          translation: Offset(.5, 0),
                          child: CustomPaint(
                            painter: GtCenterLinePainter(
                              color: context.palette.stroke.soft,
                            ),
                            child: Center(
                              child: widget.middleIcon ?? separator,
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: textField),
                    ],
                  ),
                  const GtGap.yMd(),
                  _GtTransferParticipantWidget(
                    key: ValueKey(second.label),
                    data: second,
                    footerSuffix: second.validate ? footer : null,
                    footerStyle: second.validate ? subStyle : null,
                  ),
                ],
              ),
            ),
            Align(
              alignment: .center,
              child: GtSizedBox(
                width: 20,
                height: context.spacingMd,
                child: RepaintBoundary(
                  child: ClipPath(
                    clipper: ConcaveRadiusClipper(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: context.palette.bg.weak),
                    ),
                  ),
                ),
              ),
            ),
            GtTransferCategoryField(
              controller: widget.categoryController,
              onChanged: widget.onCategoryChanged,
              leading: GtTextField(
                controller: widget.noteController,
                hintText: widget.noteHint,
                inputFormatters: _noteFormatters,
                isEnabled: widget.isNoteEnabled ?? widget.isEnabled,
                decoration: context.inputStyles.plainDecoration(),
                onChanged: widget.onNoteChanged,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The formatters every transfer note is typed through, as a narration.
///
/// [AppNarrationFormatter] drops characters outside the narration rule as they
/// are typed or pasted, and the length limit stops typing at
/// [AppNarrationFormatter.maxLength]. Text set on the note controller in code,
/// such as a restored draft, bypasses them; check it with
/// [AppValidators.narrationValidator].
List<TextInputFormatter> get _noteFormatters => [
  AppNarrationFormatter(),
  LengthLimitingTextInputFormatter(AppNarrationFormatter.maxLength),
];

/// A specialized compound input field designed for FX money transfer screens.
class GtFxTransferField extends GtStatefulWidget {
  /// The controller for the source amount input field.
  final GtInputController sourceAmountController;

  /// The controller for the target amount input field.
  final GtInputController targetAmountController;

  /// The controller for the note input field.
  ///
  /// The note is a narration: typing and pasting keep to
  /// [AppNarrationFormatter]'s characters and
  /// [AppNarrationFormatter.maxLength] characters.
  final GtInputController noteController;

  /// The controller that manages the category of the transfer.
  ///
  /// Seed it with a stored category to show that category when the field
  /// opens. The caller owns it and disposes it; when null, the category field
  /// creates and disposes its own.
  final GtTransactionCategoryController? categoryController;

  /// The hint text displayed inside the note input field.
  final String noteHint;

  /// Callback invoked whenever the source amount changes.
  final OnChanged<String?>? onSourceAmountChanged;

  /// Callback invoked whenever the target amount changes.
  final OnChanged<String?>? onTargetAmountChanged;

  /// Callback invoked whenever the note changes.
  final OnChanged<String?>? onNoteChanged;

  /// Callback invoked whenever the category changes.
  final OnChanged<GtTransactionCategory?>? onCategoryChanged;

  /// Whether the transfer field is interactive and can be modified. Defaults to true.
  ///
  /// This covers the amount and, unless [isNoteEnabled] is set, the note.
  final bool isEnabled;

  /// Whether the note input is interactive and can be modified.
  ///
  /// Set it to keep the note editable while [isEnabled] locks the amount,
  /// such as on a fixed price. When null, the note follows [isEnabled].
  final bool? isNoteEnabled;

  /// The minimum allowable amount for the transfer.
  final num? min;

  /// The maximum allowable amount for the transfer.
  ///
  /// When set, this is the ceiling even if it is above the validated
  /// participant's balance, such as a balance plus overdraft headroom. When
  /// null, the amount is capped at that balance.
  final num? max;

  /// The icon to display between the two participants.
  final Widget? middleIcon;

  /// The first participant in the transfer.
  final GtTransferParticipantData firstParticipant;

  /// The second participant in the transfer.
  final GtTransferParticipantData secondParticipant;

  /// The content to display between the two participants.
  final Widget? child;

  /// When the source amount is validated without the app calling
  /// [FormState.validate].
  ///
  /// When this or the enclosing [GtForm] sets a mode other than
  /// [AutovalidateMode.disabled], every change to either amount marks the
  /// source amount as changed for its [Form] before [onSourceAmountChanged]
  /// or [onTargetAmountChanged] runs. So [AutovalidateMode.onUserInteraction]
  /// shows the error as the amounts change and clears it once the source
  /// amount is valid again. Defaults to [AutovalidateMode.disabled].
  final AutovalidateMode autovalidateMode;

  /// Creates a new [GtFxTransferField].
  const GtFxTransferField({
    super.key,
    required this.sourceAmountController,
    required this.targetAmountController,
    required this.noteController,
    required this.firstParticipant,
    required this.secondParticipant,
    required this.noteHint,
    this.categoryController,
    this.onCategoryChanged,
    this.onSourceAmountChanged,
    this.onTargetAmountChanged,
    this.onNoteChanged,
    this.isEnabled = true,
    this.isNoteEnabled,
    this.max,
    this.min,
    this.middleIcon,
    this.child,
    this.autovalidateMode = .disabled,
  });

  @override
  State<GtFxTransferField> createState() => _GtFxTransferFieldState();
}

/// The state for [GtFxTransferField].
class _GtFxTransferFieldState extends State<GtFxTransferField> {
  /// The key of the [FormField] that validates the source amount.
  final _fieldKey = GlobalKey<FormFieldState<TextEditingController>>();

  /// The source amount last reported to the [FormField].
  late String _reportedSource;

  /// The target amount last reported to the [FormField].
  late String _reportedTarget;

  /// The text controller of [GtFxTransferField.sourceAmountController].
  TextEditingController get _sourceCtrl {
    return widget.sourceAmountController.controller;
  }

  /// The text controller of [GtFxTransferField.targetAmountController].
  TextEditingController get _targetCtrl {
    return widget.targetAmountController.controller;
  }

  @override
  void initState() {
    super.initState();
    _reportedSource = _sourceCtrl.text;
    _reportedTarget = _targetCtrl.text;
    _sourceCtrl.addListener(_reportSourceChange);
    _targetCtrl.addListener(_reportTargetChange);
  }

  @override
  void didUpdateWidget(covariant GtFxTransferField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSource = oldWidget.sourceAmountController.controller;
    final oldTarget = oldWidget.targetAmountController.controller;
    if (oldSource != _sourceCtrl) {
      oldSource.removeListener(_reportSourceChange);
      _reportedSource = _sourceCtrl.text;
      _sourceCtrl.addListener(_reportSourceChange);
    }
    if (oldTarget != _targetCtrl) {
      oldTarget.removeListener(_reportTargetChange);
      _reportedTarget = _targetCtrl.text;
      _targetCtrl.addListener(_reportTargetChange);
    }
  }

  @override
  void dispose() {
    _sourceCtrl.removeListener(_reportSourceChange);
    _targetCtrl.removeListener(_reportTargetChange);
    super.dispose();
  }

  /// Reports an edit of the source amount to the [FormField], which
  /// re-validates it under [AutovalidateMode.onUserInteraction].
  void _reportSourceChange() {
    if (_sourceCtrl.text == _reportedSource) return;
    _reportedSource = _sourceCtrl.text;
    _fieldKey.currentState?.notifyChanged(_sourceCtrl);
  }

  /// Reports an edit of the target amount to the [FormField], which
  /// re-validates the source amount it is converted from.
  void _reportTargetChange() {
    if (_targetCtrl.text == _reportedTarget) return;
    _reportedTarget = _targetCtrl.text;
    // The validator reads the source amount, whichever amount was edited.
    _fieldKey.currentState?.notifyChanged(_sourceCtrl);
  }

  /// The balance of the participant being validated, or zero if neither is.
  double get balance {
    final first = widget.firstParticipant;
    final second = widget.secondParticipant;
    double? value;

    if (first.validate) value = first.balance;
    if (second.validate) value = second.balance;

    return value ?? 0;
  }

  /// Whether either participant asks for the amount to be validated.
  bool get isValidated {
    return widget.firstParticipant.validate ||
        widget.secondParticipant.validate;
  }

  /// Whether the participant being validated masks its balance.
  bool get isBalanceObscured {
    final first = widget.firstParticipant;
    final second = widget.secondParticipant;
    if (second.validate) return second.obscureBalance;
    return first.validate && first.obscureBalance;
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.firstParticipant;
    final second = widget.secondParticipant;
    final separator = GtSvg(
      GtVectors.trendDown,
      width: context.dp(20.px),
      isDecorative: true,
    );

    return FormField<TextEditingController>(
      key: _fieldKey,
      initialValue: _sourceCtrl,
      autovalidateMode: widget.autovalidateMode,
      // The amount fields clear themselves on a reset, which is not an edit.
      onReset: () {
        _reportedSource = '';
        _reportedTarget = '';
      },
      validator: (text) {
        if (!isValidated) return null;
        if (widget.max == null && isBalanceObscured) {
          // The balance is the ceiling here. Checking it on its own reports
          // insufficient funds rather than quoting the masked balance.
          return AppValidators.balanceValidator(text?.text, balance: balance) ??
              AppValidators.amountValidator(text?.text, minAmount: widget.min);
        }
        if (widget.min != null || widget.max != null) {
          return AppValidators.amountValidator(
            text?.text,
            minAmount: widget.min,
            maxAmount: widget.max ?? balance,
          );
        }
        return AppValidators.balanceValidator(
          widget.sourceAmountController.text,
          balance: balance,
        );
      },
      builder: (field) {
        GtInputDecoration decoration = context.inputStyles
            .fxTransferInputStyle();
        String? footer;
        TextStyle? subStyle;

        if (field.hasError) {
          footer = field.errorText;
          subStyle = decoration.errorStyle;
          decoration = decoration.copyWith(
            textStyle: decoration.textStyle.copyWith(
              color: context.palette.error.base,
            ),
          );
        }

        final sourceField = GtTextField(
          key: PageStorageKey("$balance-${first.label}-${second.label}"),
          decoration: decoration,
          isEnabled: widget.isEnabled,
          hintText: "0.00",
          inputFormatters: [AppAmountFormatter()],
          controller: widget.sourceAmountController,
          textAlign: .end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: widget.onSourceAmountChanged,
          autofillHints: const [AutofillHints.transactionAmount],
          autoCorrect: false,
          scaleToFit: true,
        );

        final targetField = GtTextField(
          key: PageStorageKey("$balance-${first.label}-${second.label}"),
          decoration: decoration,
          isEnabled: widget.isEnabled,
          hintText: "0.00",
          inputFormatters: [AppAmountFormatter()],
          controller: widget.targetAmountController,
          textAlign: .end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: widget.onTargetAmountChanged,
          autofillHints: const [AutofillHints.transactionAmount],
          autoCorrect: false,
          scaleToFit: true,
        );

        return Column(
          crossAxisAlignment: .stretch,
          children: [
            GtCard(
              padding: context.insets.symmetricDp(
                vertical: 16.px,
                horizontal: 12.px,
              ),
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .stretch,
                children: [
                  Row(
                    spacing: context.spacingSm,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _GtTransferParticipantWidget(
                          key: ValueKey(first.label),
                          data: first,
                          footerSuffix: first.validate ? footer : null,
                          footerStyle: first.validate ? subStyle : null,
                          crossAxisAlignment: .start,
                          maxLines: 1,
                        ),
                      ),
                      Expanded(flex: 4, child: sourceField),
                    ],
                  ),
                  const GtGap.yBase(),
                  Row(
                    spacing: context.spacingSectionMd,
                    children: [
                      GtSizedBox(
                        height: 90,
                        width: 20,
                        child: FractionalTranslation(
                          translation: Offset(.5, 0),
                          child: CustomPaint(
                            painter: GtCenterLinePainter(
                              color: context.palette.stroke.soft,
                            ),
                            child: Center(
                              child: widget.middleIcon ?? separator,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: .horizontal,
                          physics: const GtMarqueeScrollPhysics(),
                          child: widget.child ?? const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
                  const GtGap.yMd(),
                  Row(
                    spacing: context.spacingSm,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _GtTransferParticipantWidget(
                          key: ValueKey(second.label),
                          data: second,
                          footerSuffix: second.validate ? footer : null,
                          footerStyle: second.validate ? subStyle : null,
                          maxLines: 1,
                        ),
                      ),
                      Expanded(flex: 4, child: targetField),
                    ],
                  ),
                ],
              ),
            ),
            Align(
              alignment: .center,
              child: GtSizedBox(
                width: 20,
                height: context.spacingMd,
                child: RepaintBoundary(
                  child: ClipPath(
                    clipper: ConcaveRadiusClipper(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: context.palette.bg.weak),
                    ),
                  ),
                ),
              ),
            ),
            GtTransferCategoryField(
              controller: widget.categoryController,
              onChanged: widget.onCategoryChanged,
              leading: GtTextField(
                controller: widget.noteController,
                hintText: widget.noteHint,
                inputFormatters: _noteFormatters,
                isEnabled: widget.isNoteEnabled ?? widget.isEnabled,
                decoration: context.inputStyles.plainDecoration(),
                onChanged: widget.onNoteChanged,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A private widget that renders one participant of a transfer as a tile.
class _GtTransferParticipantWidget extends GtStatelessWidget {
  /// The participant to display.
  final GtTransferParticipantData data;

  /// Extra subtitle text, such as a validation error, shown after the balance.
  final String? footerSuffix;

  /// An optional style for the subtitle, used to highlight errors.
  final TextStyle? footerStyle;

  /// The tile's cross-axis alignment when a name or footer is shown.
  final CrossAxisAlignment crossAxisAlignment;

  /// The maximum number of lines for the tile's text.
  final int? maxLines;

  /// Creates a [_GtTransferParticipantWidget].
  const _GtTransferParticipantWidget({
    super.key,
    required this.data,
    required this.footerSuffix,
    this.crossAxisAlignment = .end,
    this.footerStyle,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final imageSize = context.dp(40.px);
    final balance = data.formattedBalance;
    final style = context.textStyles;
    final titleStyle = style.title2xs(color: palette.text.disabled);
    final hasFooter = footerSuffix.hasValue && balance.hasValue;
    Widget? tag;
    Widget? errorWidget;

    if (data.tag != null) tag = GtImage(image: data.tag!, isDecorative: true);

    if (data.errorImage case AppImageData fallback) {
      errorWidget = GtImage(
        image: fallback,
        width: imageSize,
        height: imageSize,
        isDecorative: true,
      );
    }

    return GtInkWell(
      role: .button,
      onTap: data.onTap,
      child: GtTransactionParticipantListTile(
        (data.name ?? data.label).upper,
        titleStyle: switch (data.name.hasValue) {
          false => titleStyle,
          _ => null,
        },
        superscript: switch (data.name.hasValue) {
          true => data.label,
          _ => null,
        },
        leading: switch (data.imageType) {
          .image => GtImage(
            image: data.image,
            width: imageSize,
            height: imageSize,
            isDecorative: true,
            errorWidget: errorWidget,
          ),
          _ => GtAvatar(
            avatar: data.image,
            size: imageSize,
            initials: data.name.initials,
            tag: tag,
            errorWidget: errorWidget,
          ),
        },
        subtitle: switch ((balance.hasValue, footerSuffix.hasValue)) {
          (true, true) => "${data.formattedBalance} - $footerSuffix",
          (true, _) => data.formattedBalance,
          (_, true) => footerSuffix,
          _ => null,
        },
        crossAxisAlignment: switch ((data.name.hasValue, hasFooter)) {
          (false, false) => .center,
          _ => crossAxisAlignment,
        },
        subStyle: footerStyle,
        maxLines: maxLines,
        titleMiddleEllipsis: data.middleEllipsis,
      ),
    );
  }
}

/// A dropdown widget for selecting a transaction category.
class GtTransferCategoryField extends GtStatefulWidget {
  /// The controller that manages the category of the transfer.
  ///
  /// Seed it with a stored category to show that category when the field
  /// opens. The caller owns it and disposes it; when null, the field creates
  /// and disposes its own.
  final GtTransactionCategoryController? controller;

  /// Callback invoked whenever the category changes.
  final OnChanged<GtTransactionCategory?>? onChanged;

  /// The widget to display when there are no categories.
  final Widget? emptyWidget;

  /// The widget to display while loading categories.
  final Widget? loadingWidget;

  /// The leading widget.
  final Widget? leading;

  /// Indicates whether the category field is enabled.
  final bool isEnabled;

  /// The heading of the picker sheet, drawn in capitals. Null names it
  /// [GtA11yStrings.category], "Category".
  final String? sheetTitle;

  /// Creates a new [GtTransferCategoryField].
  const GtTransferCategoryField({
    super.key,
    this.controller,
    this.onChanged,
    this.emptyWidget,
    this.loadingWidget,
    this.leading,
    this.isEnabled = true,
    this.sheetTitle,
  });

  @override
  State<GtTransferCategoryField> createState() =>
      _GtTransferCategoryFieldState();
}

/// The state for [GtTransferCategoryField].
class _GtTransferCategoryFieldState extends State<GtTransferCategoryField>
    with GtBottomSheetMixin, GtTransactionCategoryMixin {
  /// The category controller, either [GtTransferCategoryField.controller] or
  /// one this state created and disposes.
  late final GtTransactionCategoryController controller;

  @override
  void initState() {
    super.initState();
    late final defaultCtrl = GtTransactionCategoryController(
      defaultInputCategories.first,
      categories: defaultInputCategories,
    );
    controller = widget.controller ?? defaultCtrl;

    if (!controller.categories.hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.categories = defaultInputCategories;
        if (controller.value == null) {
          controller.select(defaultInputCategories.first);
        }
      });
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) controller.dispose();
    super.dispose();
  }

  /// The category shown when none is selected.
  GtTransactionCategory get _fallbackCategory {
    return defaultInputCategories.first;
  }

  /// The controller's categories as dropdown data, or the defaults if empty.
  FutureOr<List<GtDropdownData<GtTransactionCategory>>>
  get _allCategories async {
    List<GtTransactionCategory> categories = controller.categories;

    if (!categories.hasValue) categories = defaultInputCategories;

    return categories.mapList((it) => it.dropdownData);
  }

  /// Opens a [GtDropDownModal] for picking a category, unless disabled.
  void _showSheet() {
    if (!widget.isEnabled) return;
    final dropdownController = GtDropdownInputController(
      selection: controller.value?.dropdownData,
    );
    showDraggableSheet(
      context,
      useRootNavigator: false,
      builder: (scrollController) => GtDropDownModal<GtTransactionCategory>(
        autoFocus: true,
        scrollController,
        // `133:5584` heads the sheet at the leading edge, with the close
        // opposite it, in the 24 heading on a 24 line.
        header: GtModalAppBar.title(
          title: widget.sheetTitle ?? GtA11yStrings.category,
          style: context.textStyles.h5(heightPx: 24),
          horizontalSpacing: context.spacingSectionSm,
          action: const GtCancelButton(),
        ),
        // The header carries the close, so the search row does not.
        showSearchClose: false,
        controller: dropdownController,
        options: _allCategories,
        debounceTime: 500.milliseconds,
        emptyWidget: widget.emptyWidget,
        loadingWidget: widget.loadingWidget,
        builder: (value, value2) {
          return GtSelectionListTile(
            value.label.value,
            value: value,
            isSelected: value == value2.selection,
            // `133:5584` sets every category name in Title/XS.
            titleStyle: context.textStyles.labelS(weight: .w600),
            leading: GtImage(
              image: value.value.image.adapt(context),
              width: context.dp(32.px),
              height: context.dp(32.px),
              isDecorative: true,
            ),
            onSelect: (val) {
              value2.selection = value;
              controller.select(value.value);
              context.maybePop();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.onChanged?.call(value.value);
              });
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final decoration = context.inputStyles.plainDecoration();

    Widget child = GtDisabledOverlay(
      !widget.isEnabled,
      child: GtInkWell(
        role: .button,
        borderRadius: context.borderRadiusXl,
        hapticFeedbackType: .medium,
        onTap: _showSheet,
        child: Container(
          constraints: decoration.constraints,
          padding: decoration.padding,
          decoration: decoration.decoration,
          alignment: .center,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, child) {
              final category = controller.value ?? _fallbackCategory;
              final size = context.dp(32.px);

              // The icon is decorative, so the picker is named in words, as
              // in "Category, Bills".
              return Semantics(
                label: GtA11yStrings.category,
                value: category.label,
                child: Row(
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .center,
                  spacing: context.spacingBase,
                  mainAxisSize: .min,
                  children: [
                    GtImage(
                      image: category.image.adapt(context),
                      width: size,
                      height: size,
                      isDecorative: true,
                    ),
                    GtIcon(GtIcons.chevronDown, size: context.dp(16.px)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    if (widget.leading != null) {
      child = Row(
        spacing: context.spacingBase,
        children: [
          Expanded(child: widget.leading!),
          child,
        ],
      );
    }

    return child;
  }
}
