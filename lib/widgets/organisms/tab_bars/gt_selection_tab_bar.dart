import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// A scrollable, horizontal tab bar that displays a list of selectable tabs.
///
/// This widget uses a [GtTabController] to manage the active tab state and
/// renders either standard or alternate (selection) style tab pills based on
/// the [useAlternateStyle] flag.
class GtSelectionTabbar<T> extends GtStatefulWidget {
  /// The list of tab data objects defining the labels, values, and icons for each tab.
  ///
  /// Passing a new list writes the incoming instance of the selected tab back
  /// to [controller] once the frame settles, so a tab relabelled while it is
  /// on screen leaves [GtTabController.value] holding the new label and icon
  /// rather than the ones it was seeded with.
  final List<GtTabData<T>> tabs;

  /// The controller that manages the currently selected tab.
  final GtTabController<T> controller;

  /// An optional callback triggered whenever the active tab changes.
  final OnChanged<T>? onChangeTab;

  /// Whether to use the alternate selection style ([GtSelectionPill])
  /// instead of the default tab style. Defaults to false.
  final bool useAlternateStyle;

  /// An optional custom style configuration to apply to the tab pills.
  final GtTabPillStyle? style;

  /// An optional custom padding to apply to the tab bar.
  final EdgeInsetsGeometry? padding;

  /// Whether to scroll the tab into view when selected.
  final bool autoScroll;

  /// Whether the shared active indicator glides between selected tabs.
  final bool enableIndicatorAnimation;

  /// Whether the tabs share the full width equally instead of hugging their
  /// labels in a scrolling row. Defaults to false.
  final bool fill;

  /// Creates a [GtSelectionTabbar].
  const GtSelectionTabbar({
    super.key,
    required this.tabs,
    required this.controller,
    this.onChangeTab,
    this.useAlternateStyle = false,
    this.style,
    this.padding,
    this.autoScroll = false,
    this.enableIndicatorAnimation = true,
    this.fill = false,
  }) : assert(tabs.length > 0);

  @override
  State<GtSelectionTabbar<T>> createState() => _GtSelectionTabbarState<T>();
}

/// The state for [GtSelectionTabbar], which measures the selected tab so a
/// shared indicator can glide to it.
class _GtSelectionTabbarState<T> extends State<GtSelectionTabbar<T>> {
  /// Identifies the row of tabs, the frame the indicator is positioned in.
  final GlobalKey _tabRowKey = GlobalKey();

  /// One key per tab, to measure the selected tab's position.
  late List<GlobalKey> _tabKeys;

  /// Where the selected tab sits within the row, which the indicator fills.
  ///
  /// Null until measured, and when no tab is selected.
  Rect? _indicatorRect;

  /// Whether a measure of the indicator is already queued for after the frame.
  bool _measureScheduled = false;

  /// Whether a refresh of the selected tab is already queued for after the
  /// frame.
  bool _refreshScheduled = false;

  @override
  void initState() {
    super.initState();
    _tabKeys = List<GlobalKey>.generate(widget.tabs.length, (_) => GlobalKey());
    if (!widget.controller.hasValue) {
      widget.controller.value = widget.tabs.first;
    }
    widget.controller.addListener(_handleSelectionChanged);
    _scheduleIndicatorMeasure();
  }

  @override
  void didUpdateWidget(covariant GtSelectionTabbar<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleSelectionChanged);
      if (!widget.controller.hasValue) {
        widget.controller.value = widget.tabs.first;
      }
      widget.controller.addListener(_handleSelectionChanged);
    }
    if (oldWidget.tabs.length != widget.tabs.length) {
      _tabKeys = List<GlobalKey>.generate(
        widget.tabs.length,
        (_) => GlobalKey(),
      );
      _indicatorRect = null;
    }
    if (!identical(oldWidget.tabs, widget.tabs)) {
      _scheduleSelectedTabRefresh();
    }
    _scheduleIndicatorMeasure();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleSelectionChanged);
    super.dispose();
  }

  /// Rebuilds and re-measures the indicator when the controller's tab changes.
  void _handleSelectionChanged() {
    if (!mounted) return;
    setState(() {});
    _scheduleIndicatorMeasure();
  }

  /// Writes the incoming instance of the selected tab back to the controller,
  /// so a tab relabelled while it is on screen stops reading as its old label.
  ///
  /// Deferred to after the frame because the controller notifies when the
  /// label changed, and [didUpdateWidget] runs while the tree is building —
  /// notifying there would rebuild a listener mid-build.
  void _scheduleSelectedTabRefresh() {
    if (_refreshScheduled) return;
    _refreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshScheduled = false;
      if (!mounted) return;
      _refreshSelectedTab();
    });
  }

  /// Replaces the controller's selected tab with its instance in the current
  /// [GtSelectionTabbar.tabs].
  ///
  /// The instances are equal by value, so the controller only notifies when the
  /// label or icon actually moved.
  void _refreshSelectedTab() {
    final activeTab = widget.controller.value;
    if (activeTab == null) return;
    final activeIndex = widget.tabs.indexOf(activeTab);
    if (activeIndex < 0) return;
    // Equal by value, so the controller stays quiet unless the label or icon
    // actually moved.
    widget.controller.value = widget.tabs[activeIndex];
  }

  /// Queues one [_measureIndicator] for after the frame, once at a time.
  void _scheduleIndicatorMeasure() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      _measureIndicator();
    });
  }

  /// Records where the selected tab sits within the row, or clears the
  /// indicator when no tab is selected.
  void _measureIndicator() {
    final activeTab = widget.controller.value;
    if (activeTab == null) {
      _clearIndicator();
      return;
    }
    final activeIndex = widget.tabs.indexOf(activeTab);
    if (activeIndex < 0 || activeIndex >= _tabKeys.length) {
      _clearIndicator();
      return;
    }

    final rowBox = _tabRowKey.currentContext?.findRenderObject();
    final tabBox = _tabKeys[activeIndex].currentContext?.findRenderObject();
    if (rowBox is! RenderBox || tabBox is! RenderBox) return;

    final offset = tabBox.localToGlobal(Offset.zero, ancestor: rowBox);
    final nextRect = offset & tabBox.size;
    if (_indicatorRect == nextRect) return;

    setState(() => _indicatorRect = nextRect);
  }

  /// Removes the indicator, if one is showing.
  void _clearIndicator() {
    if (_indicatorRect == null) return;
    setState(() => _indicatorRect = null);
  }

  /// Selects [newTab] on the controller, then reports it to
  /// [GtSelectionTabbar.onChangeTab] after the frame.
  void _handleTabSelected(GtTabData<T> newTab) {
    widget.controller.value = newTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onChangeTab?.call(newTab.value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAlt = widget.useAlternateStyle;
    final spacing = isAlt ? context.spacingSm : context.spacingBase;
    final tabs = widget.tabs;
    final value = widget.controller.value;
    final variant = widget.style?.variant ?? .primary;
    final indicatorRect = _indicatorRect;

    _scheduleIndicatorMeasure();

    final pills = [
      for (final (index, tab) in tabs.indexed)
        KeyedSubtree(
          key: _tabKeys[index],
          child: widget.useAlternateStyle
              ? GtTabPill.selection(
                  text: tab.label,
                  style: widget.style,
                  value: tab,
                  activeValue: value,
                  icon: tab.icon,
                  autoScroll: widget.autoScroll,
                  showSelectedBackground: indicatorRect == null,
                  onSelect: _handleTabSelected,
                  variant: variant,
                  fill: widget.fill,
                  tabIndex: index,
                  tabCount: tabs.length,
                )
              : GtTabPill(
                  text: tab.label,
                  style: widget.style,
                  value: tab,
                  activeValue: value,
                  icon: tab.icon,
                  autoScroll: widget.autoScroll,
                  showSelectedBackground: indicatorRect == null,
                  onSelect: _handleTabSelected,
                  variant: variant,
                  fill: widget.fill,
                  tabIndex: index,
                  tabCount: tabs.length,
                ),
        ),
    ];

    final row = Stack(
      key: _tabRowKey,
      children: [
        if (indicatorRect != null)
          AnimatedPositioned(
            key: const Key('gt_selection_tab_indicator'),
            duration: widget.enableIndicatorAnimation
                ? GtMotion.adaptiveDuration(context, GtMotion.fluid)
                : Duration.zero,
            curve: GtSpringCurves.snappy,
            left: indicatorRect.left,
            top: indicatorRect.top,
            width: indicatorRect.width,
            height: indicatorRect.height,
            child: _GtTabIndicator(
              variant: variant,
              style: widget.style,
              borderRadius: isAlt
                  ? context.borderRadiusMd
                  : context.borderRadiusSm,
            ),
          ),
        Row(
          spacing: spacing,
          crossAxisAlignment: .center,
          children: [
            for (final pill in pills)
              widget.fill ? Expanded(child: pill) : pill,
          ],
        ),
      ],
    );

    // Filling tabs divide a bounded width, so they cannot sit in a
    // horizontal scroll view, whose width is unbounded.
    if (widget.fill) {
      return Padding(padding: widget.padding ?? .zero, child: row);
    }

    return SingleChildScrollView(
      scrollDirection: .horizontal,
      padding: widget.padding ?? .zero,
      child: row,
    );
  }
}

/// The background that glides behind the selected tab.
class _GtTabIndicator extends GtStatelessWidget {
  /// The pill variant that picks the indicator's color.
  final GtPillVariant variant;

  /// Custom pill colors, whose [GtTabPillStyle.activeBgColor] replaces the
  /// variant's color.
  final GtTabPillStyle? style;

  /// The corner radius of the indicator.
  final BorderRadius borderRadius;

  /// Creates a [_GtTabIndicator].
  const _GtTabIndicator({
    required this.variant,
    required this.style,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color =
        style?.activeBgColor ??
        switch (variant) {
          .primary => palette.primary.base,
          .neutral => palette.bg.sub,
          .featured => palette.feature.base,
          .info => palette.information.base,
          .success => palette.success.base,
          .warning => palette.warning.base,
          .error => palette.error.base,
          .highlighted => palette.highlighted.base,
          .stable => palette.stable.base,
          .verified => palette.success.base,
          .away => palette.away.base,
          _ => palette.bg.strong,
        };

    return DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: borderRadius),
    );
  }
}
