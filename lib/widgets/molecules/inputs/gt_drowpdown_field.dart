import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A type alias for a static list of [GtDropdownData] or a future that resolves to it.
typedef OptionsHolder<T> = FutureOr<List<GtDropdownData<T>>>;

/// A signature for a builder function that takes three values and returns a [Widget].
typedef ValueBuilder3<T, K, O> = Widget Function(T value, K value2, O value3);

/// A text input field that provides a dropdown selection interface via a bottom sheet.
///
/// [GtDropdownField] allows users to select an item from a provided list of [options].
/// When tapped, it opens a draggable bottom sheet containing a search field and the list of items.
/// Set [showSearch] to false for a short list that needs no search field.
///
/// A search that matches nothing shows a "no results" card under the search
/// field, and options that resolve to an empty list show [emptyWidget].
class GtDropdownField<T> extends GtStatefulWidget {
  /// The controller used to read and manipulate the input text.
  final GtDropdownInputController<T>? controller;

  /// A static list of options or a future that resolves to a list of options.
  final OptionsHolder<T> options;

  /// The title displayed at the top of the dropdown selection sheet.
  final String? sheetTitle;

  /// Custom visual styling for the input.
  ///
  /// If null, defaults to [GtInputStyles.transferInputStyle] from the current theme.
  final GtInputDecoration? decoration;

  /// An optional label displayed above the input field.
  final String? label;

  /// An optional builder to customize the appearance of individual option items in the list.
  final ValueBuilder2<GtDropdownData, GtDropdownInputController>? optionBuilder;

  /// An optional widget to display when [options] resolve to an empty list.
  ///
  /// Defaults to a [GtEmptyStateCard] reading the `noData` translation. It is
  /// also shown when loading the options fails and no [errorWidget] is given.
  final Widget? emptyWidget;

  /// An optional widget to display while loading options.
  final Widget? loadingWidget;

  /// An optional widget to display when error occurs when getting options.
  final Widget? errorWidget;

  /// An optional builder to entirely customize the list view of the dropdown options.
  ///
  /// It is only called with options to show: an empty list shows
  /// [emptyWidget], and a search that matches nothing shows a "no results"
  /// card.
  final ValueBuilder3<
    List<GtDropdownData>,
    GtDropdownInputController,
    ScrollController
  >?
  optionsBuilder;

  /// Callback invoked when an item is selected from the dropdown list.
  /// Passes the selected [GtDropdownData] item.
  final OnChanged<GtDropdownData<T>?>? onChange;

  /// How the text should be aligned horizontally. Defaults to [TextAlign.start].
  final TextAlign textAlign;

  /// Whether the input field is interactive. Defaults to true.
  final bool isEnabled;

  /// Optional validator for the selected value or typed text.
  final OnValidate<String?>? validator;

  /// Optional hint text displayed in the field when it is empty.
  final String? hintText;

  /// The action to perform when the keyboard's "done" or "next" button is pressed.
  /// Defaults to [TextInputAction.next].
  final TextInputAction textInputAction;

  /// An optional widget to display at the leading edge of the field (e.g., a search icon).
  final Widget? prefix;

  /// An optional widget to display at the trailing edge of the field (e.g., a clear icon).
  final Widget? suffix;

  /// Whether the dropdown modal should open automatically when the widget builds.
  final bool autoFocus;

  /// The duration to wait before filtering options after the user stops typing.
  /// Defaults to 2 seconds.
  final Duration? debounceTime;

  /// The vertical spacing applied between individual options in the dropdown list.
  /// Defaults to a large vertical gap ([GtGap.yLg()]).
  final GtGap optionsGap;

  /// A semantic label for the dropdown button.
  final String? dropdownSemanticLabel;

  /// Whether the sheet shows a search field above the options.
  ///
  /// Defaults to true. Pass false for a short, fixed choice, such as three
  /// dates or a handful of tax rates, that a customer reads at a glance. A
  /// sheet without a [sheetTitle] keeps its cancel button either way.
  final bool showSearch;

  /// When the field is validated without the app calling
  /// [FormState.validate].
  ///
  /// Under [AutovalidateMode.onUserInteraction], set here or on the enclosing
  /// [GtForm], the error shows as the value changes and clears once it is
  /// valid again. Defaults to [AutovalidateMode.disabled].
  final AutovalidateMode autovalidateMode;

  /// The color of the tick on the selected option in the sheet. Defaults to
  /// the palette's success color.
  ///
  /// Applies to the sheet's own [GtSelectionListTile]s, not to options drawn
  /// by [optionBuilder] or [optionsBuilder]. See
  /// [GtSelectionListTile.tickColor].
  final Color? tickColor;

  /// Creates a dropdown field with the provided [options].
  const GtDropdownField({
    super.key,
    this.controller,
    required this.options,
    this.sheetTitle,
    this.optionBuilder,
    this.optionsBuilder,
    this.label,
    this.onChange,
    this.validator,
    this.isEnabled = true,
    this.decoration,
    this.textAlign = TextAlign.start,
    this.hintText,
    this.textInputAction = TextInputAction.next,
    this.prefix,
    this.suffix,
    this.debounceTime,
    this.autoFocus = false,
    this.optionsGap = const GtGap.yLg(),
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidget,
    this.dropdownSemanticLabel,
    this.showSearch = true,
    this.autovalidateMode = .disabled,
    this.tickColor,
  }) : assert(
         optionBuilder == null || optionsBuilder == null,
         'Cannot provide both optionBuilder and optionsBuilder.',
       );

  @override
  State<GtDropdownField<T>> createState() => _GtDropdownFieldState<T>();
}

/// The state for [GtDropdownField].
class _GtDropdownFieldState<T> extends State<GtDropdownField<T>>
    with GtBottomSheetMixin {
  /// The controller managing the text and focus state.
  late final GtDropdownInputController<T> controller;

  /// The focus node that controls the focus state of the input.
  late final FocusNode focusNode;

  @override
  void initState() {
    super.initState();
    controller = widget.controller ?? GtDropdownInputController();
    focusNode = controller.focusNode;
    if (!widget.autoFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showSheet());
  }

  @override
  void dispose() {
    focusNode.unfocus();
    if (widget.controller == null) controller.dispose();
    super.dispose();
  }

  /// Opens a [GtDropDownModal] in a draggable sheet, unless disabled.
  void _showSheet() {
    if (!widget.isEnabled) return;
    showDraggableSheet(
      context,
      useRootNavigator: false,
      builder: (scrollController) => GtDropDownModal(
        autoFocus: widget.autoFocus,
        scrollController,
        controller: controller,
        title: widget.sheetTitle,
        gap: widget.optionsGap,
        options: widget.options,
        listBuilder: widget.optionsBuilder,
        debounceTime: widget.debounceTime ?? 500.milliseconds,
        builder: widget.optionBuilder,
        emptyWidget: widget.emptyWidget,
        loadingWidget: widget.loadingWidget,
        errorWidget: widget.errorWidget,
        showSearch: widget.showSearch,
        tickColor: widget.tickColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // One stop, named by the label and reading the chosen value, rather than
    // a button holding a read-only text field.
    return ListenableBuilder(
      listenable: controller.controller,
      child: IgnorePointer(
        child: GtTextField(
          excludeInputSemantics: true,
          autovalidateMode: widget.autovalidateMode,
          decoration: widget.decoration,
          isEnabled: widget.isEnabled,
          label: widget.label,
          hintText: widget.hintText,
          controller: controller,
          validator: widget.validator,
          textAlign: widget.textAlign,
          textInputAction: widget.textInputAction,
          prefix: widget.prefix,
          onChanged: (query) async {
            widget.onChange?.call(controller.selection);
          },
          suffix: widget.suffix,
        ),
      ),
      builder: (context, child) {
        final value = controller.controller.text;
        return GtInkWell(
          isEnabled: widget.isEnabled,
          semanticsLabel: [
            widget.dropdownSemanticLabel ??
                widget.label ??
                widget.hintText ??
                GtA11yStrings.showMenu(context),
            if (value.isNotEmpty) value,
          ].join(', '),
          role: .button,
          borderRadius: context.borderRadiusXl,
          hapticFeedbackType: .medium,
          onTap: _showSheet,
          onFocusChange: (value) {
            if (!value) return;
            _showSheet();
          },
          child: child,
        );
      },
    );
  }
}

/// A bottom sheet modal that presents a list of selectable options for a dropdown field.
///
/// This widget is typically used within a bottom sheet to provide a dedicated
/// interface for selecting an item from a list, including a search filter
/// unless [showSearch] is false.
///
/// A search that matches nothing shows a [GtEmptyStateCard] reading the
/// `noResults` translation under the search field, which stays so the
/// customer can correct the query.
class GtDropDownModal<T> extends GtStatefulWidget {
  /// The scroll controller used for the modal's scrollable view.
  final ScrollController scrollController;

  /// The controller used to manage the dropdown's state and selection.
  final GtDropdownInputController<T> controller;

  /// The title displayed at the top of the modal.
  final String? title;

  /// Replaces the [title] bar with a header of the caller's own, followed by
  /// a 16 gap.
  final Widget? header;

  /// Whether an untitled sheet draws its close beside the search. Turn it off
  /// when [header] carries its own close. Defaults to true.
  final bool showSearchClose;

  /// The debounce duration for the search filter input.
  final Duration debounceTime;

  /// The list of options to display, or a future resolving to it.
  final OptionsHolder<T> options;

  /// An optional widget to display when [options] resolve to an empty list.
  ///
  /// Defaults to a [GtEmptyStateCard] reading the `noData` translation. It is
  /// also shown when loading the options fails and no [errorWidget] is given.
  final Widget? emptyWidget;

  /// An optional widget to display while loading options.
  final Widget? loadingWidget;

  /// An optional widget to display when error occurs when getting options.
  final Widget? errorWidget;

  /// Whether the dropdown modal should open automatically when the widget builds.
  final bool autoFocus;

  /// An optional builder for individual option list tiles.
  final ValueBuilder2<GtDropdownData<T>, GtDropdownInputController>? builder;

  /// An optional builder to completely override the list rendering.
  ///
  /// It is only called with options to show; see [emptyWidget].
  final ValueBuilder3<
    List<GtDropdownData>,
    GtDropdownInputController,
    ScrollController
  >?
  listBuilder;

  /// The vertical spacing applied between individual options in the dropdown list.
  final GtGap gap;

  /// Whether a search field is shown above the options.
  ///
  /// Defaults to true. When false, a modal without a [title] still shows its
  /// cancel button, on its own in the search field's place.
  final bool showSearch;

  /// The color of the tick on the selected option. Defaults to the palette's
  /// success color.
  ///
  /// Applies to the modal's own [GtSelectionListTile]s, not to options drawn
  /// by [builder] or [listBuilder]. See [GtSelectionListTile.tickColor].
  final Color? tickColor;

  /// Creates a [GtDropDownModal].
  const GtDropDownModal(
    this.scrollController, {
    super.key,
    this.title,
    this.header,
    this.showSearchClose = true,
    this.builder,
    this.listBuilder,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidget,
    required this.options,
    required this.controller,
    required this.debounceTime,
    required this.autoFocus,
    this.gap = const GtGap.yLg(),
    this.showSearch = true,
    this.tickColor,
  });

  @override
  State<GtDropDownModal> createState() => _GtDropDownModalState<T>();
}

/// The state for [GtDropDownModal].
class _GtDropDownModalState<T> extends State<GtDropDownModal<T>>
    with AppTaskMixin {
  /// The debouncer used to delay filtering until the user stops typing.
  late final AppDebouncer debouncer;

  /// The full list of options resolved from [GtDropDownModal.options].
  List<GtDropdownData<T>> options = [];

  /// The options currently shown, narrowed by the search query.
  late final ValueNotifier<List<GtDropdownData<T>>> presentedOptions;

  /// The pending task that resolves [GtDropDownModal.options].
  late final Future<List<GtDropdownData<T>>> _optionsFuture;

  @override
  void initState() {
    super.initState();
    debouncer = AppDebouncer(widget.debounceTime);
    presentedOptions = ValueNotifier(options);
    _optionsFuture = _getOptions();
  }

  @override
  void dispose() {
    debouncer.abort();
    presentedOptions.dispose();
    super.dispose();
  }

  /// Resolves [GtDropDownModal.options] into [options] and [presentedOptions],
  /// falling back to an empty list if the task fails.
  Future<List<GtDropdownData<T>>> _getOptions() async {
    final data = await tryRunThrowableTask(() async => await widget.options);
    options = data ?? [];
    presentedOptions.value = options;
    return options;
  }

  /// Whether the search field is drawn: there is nothing to search when the
  /// options resolved to an empty list.
  bool get _showsSearchField => widget.showSearch && options.hasValue;

  /// Whether the row above the options is drawn: for the search field, or
  /// for the cancel button a modal without a title has nowhere else to put.
  /// Whether the close sits beside the search: an untitled sheet's, unless
  /// [GtDropDownModal.showSearchClose] turns it off.
  bool get _showsSearchClose =>
      widget.showSearchClose && !widget.title.hasValue;

  bool get _showsSearchRow => _showsSearchField || _showsSearchClose;

  /// Narrows [presentedOptions] to those matching [query] after a debounce.
  void _filterOptions(String? query) {
    debouncer.abort();
    debouncer.run(() {
      presentedOptions.value = options.whereList((it) => it.filter(query));
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<GtDropdownData<T>>>(
      future: _optionsFuture,
      builder: (context, task) {
        // A resolved empty list still counts as loaded, so it is told apart
        // by [options] below rather than by the snapshot's data.
        final isLoading = task.isLoading;

        return Column(
          crossAxisAlignment: .stretch,
          children: [
            if (widget.header case final header?) ...[
              header,
              const GtGap.yLg(),
            ] else if (widget.title.hasValue) ...[
              GtModalAppBar(title: widget.title),
              const GtGap.ySectionSm(),
            ] else
              const GtGap.ySectionSm(),
            if (!isLoading && _showsSearchRow)
              Padding(
                padding: context.insets.defaultHorizontalInsets,
                child: Row(
                  mainAxisAlignment: .end,
                  crossAxisAlignment: .center,
                  spacing: context.spacingMd,
                  children: [
                    if (_showsSearchField)
                      Expanded(
                        child: GtSearchField(
                          onChange: _filterOptions,
                          autoFocus: widget.autoFocus,
                          decoration: context.inputStyles
                              .smWhiteSearchDecoration(),
                        ),
                      ),
                    if (_showsSearchClose) GtCancelButton(size: .medium),
                  ],
                ),
              ),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  presentedOptions,
                  widget.controller.selectionNotifier,
                ]),
                builder: (_, child) {
                  final options = presentedOptions.value;

                  if (isLoading) {
                    return widget.loadingWidget ?? GtSpinner();
                  }

                  if (task.hasError && widget.errorWidget != null) {
                    return widget.errorWidget!;
                  }

                  if (this.options.isEmpty) {
                    return widget.emptyWidget ??
                        _GtDropDownModalEmptyState(
                          widget.scrollController,
                          icon: GtIcons.file,
                          description: 'noData'.tr(),
                        );
                  }

                  if (options.isEmpty) {
                    return _GtDropDownModalEmptyState(
                      widget.scrollController,
                      icon: GtIcons.search,
                      description: 'noResults'.tr(),
                    );
                  }

                  if (widget.listBuilder != null) {
                    return widget.listBuilder!(
                      options,
                      widget.controller,
                      widget.scrollController,
                    );
                  }

                  return ListView.separated(
                    padding: context.insets.allDp(16.px),
                    separatorBuilder: (context, index) => widget.gap,
                    controller: widget.scrollController,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final value = options[index];
                      final isSelected = widget.controller.selection == value;

                      if (widget.builder != null) {
                        return widget.builder!(
                          options[index],
                          widget.controller,
                        );
                      }

                      Widget? leading = switch (value.leading) {
                        AppImageData(:final imageData) => GtImage(
                          image: imageData,
                          isDecorative: true,
                          width: value.leadingSize ?? context.dp(32.px),
                          height: value.leadingSize ?? context.dp(32.px),
                        ),
                        _ => null,
                      };

                      return GtSelectionListTile(
                        value.computedLabel,
                        value: value,
                        isSelected: isSelected,
                        leading: leading,
                        tickColor: widget.tickColor,
                        onSelect: (value) {
                          widget.controller.selection = value;
                          context.maybePop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A [GtEmptyStateCard] at the top of a [GtDropDownModal]'s options area.
///
/// It sits in a list on the modal's [scrollController], padded like the
/// options, so the sheet still drags and the card stays above the keyboard.
class _GtDropDownModalEmptyState extends GtStatelessWidget {
  /// The scroll controller of the sheet the modal is in.
  final ScrollController scrollController;

  /// The icon shown above [description].
  final IconData icon;

  /// The text explaining why there are no options.
  final String description;

  /// Creates a [_GtDropDownModalEmptyState].
  const _GtDropDownModalEmptyState(
    this.scrollController, {
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: context.insets.allDp(16.px),
      controller: scrollController,
      children: [GtEmptyStateCard(icon: icon, description: description)],
    );
  }
}
