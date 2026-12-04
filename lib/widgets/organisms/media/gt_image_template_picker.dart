import 'package:flutter/material.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

/// The two sets of templates a [GtImageTemplatePicker] offers, in the order
/// its tabs show them.
enum GtImageTemplateSet {
  /// [GtNetworkImages.photoTemplates], led by the Upload tile.
  photos,

  /// [GtNetworkImages.illustrationTemplates].
  illustrations,
}

/// Lets the customer choose an image from the hosted templates, or upload
/// one of their own.
///
/// Two tabs share the width: Photos, which opens first, and Illustrations.
/// Each shows its templates three to a row. When [onUpload] is given, an
/// Upload tile leads the photos.
///
/// Illustrations follow the palette in scope. Under a palette with
/// [GtPalette.usesRedIllustration] set, the tiles show the red templates and
/// [onSelect] receives the red one, so what the customer picks is what they
/// saw.
///
/// The picker sizes itself to its content and does not scroll, so place it
/// in a scrolling body.
class GtImageTemplatePicker extends GtStatefulWidget {
  /// Called with the template the customer tapped.
  final OnChanged<AppImageData> onSelect;

  /// Called when the customer taps the Upload tile. Null hides the tile.
  final OnPressed? onUpload;

  /// Creates a [GtImageTemplatePicker].
  const GtImageTemplatePicker({
    required this.onSelect,
    this.onUpload,
    super.key,
  });

  @override
  State<GtImageTemplatePicker> createState() => _GtImageTemplatePickerState();
}

/// The state for [GtImageTemplatePicker], which owns the controller of its
/// Photos and Illustrations tabs.
class _GtImageTemplatePickerState extends State<GtImageTemplatePicker> {
  /// Selects which [GtImageTemplateSet] the tabs show.
  final _controller = GtTabController<GtImageTemplateSet>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tabs = [
      GtTabData(value: GtImageTemplateSet.photos, label: 'photos'.ctr()),
      GtTabData(
        value: GtImageTemplateSet.illustrations,
        label: 'illustrations'.ctr(),
      ),
    ];

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      spacing: context.spacingSectionSm,
      children: [
        GtTabbar(
          tabs: tabs,
          controller: _controller,
          fill: true,
          style: GtTabPillStyle(
            variant: .primary,
            bgColor: palette.bg.weak,
            // Figma's stroke/soft-400 is #A3A3A3, which the DS names text.soft.
            textColor: palette.text.soft,
            textStyle: context.textStyles.button2s(),
          ),
        ),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final set = _controller.value?.value ?? GtImageTemplateSet.photos;
            return switch (set) {
              .photos => _GtTemplateGrid(
                templates: GtNetworkImages.photoTemplates,
                borderRadius: context.borderRadiusMd,
                onSelect: widget.onSelect,
                onUpload: widget.onUpload,
              ),
              .illustrations => _GtTemplateGrid(
                templates: GtNetworkImages.illustrationTemplates,
                borderRadius: context.borderRadiusXl,
                onSelect: widget.onSelect,
              ),
            };
          },
        ),
      ],
    );
  }
}

/// Three square tiles to a row, the Upload tile first when [onUpload] is set.
class _GtTemplateGrid extends GtStatelessWidget {
  /// The templates to show, each with its label and the image it resolves to.
  final List<({String label, String value})> templates;

  /// The corner radius of each template tile.
  final BorderRadius borderRadius;

  /// Called with the template the customer tapped.
  final OnChanged<AppImageData> onSelect;

  /// Called when the customer taps the Upload tile. Null leaves the tile out.
  final OnPressed? onUpload;

  /// Creates a [_GtTemplateGrid].
  const _GtTemplateGrid({
    required this.templates,
    required this.borderRadius,
    required this.onSelect,
    this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    final gap = context.spacingLg;
    final upload = onUpload;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Floored so three tiles and two gaps never round past the width
        // and push the third tile onto the next row.
        final side = ((constraints.maxWidth - gap * 2) / 3).floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            if (upload != null) _GtUploadTile(side: side, onPressed: upload),
            for (final (:label, :value) in templates)
              _GtTemplateTile(
                image: AppImageData(value.adapt(context), name: label),
                side: side,
                borderRadius: borderRadius,
                onSelect: onSelect,
              ),
          ],
        );
      },
    );
  }
}

/// A square tile showing one template, which [onSelect] receives when tapped.
class _GtTemplateTile extends GtStatelessWidget {
  /// The template the tile shows and selects.
  final AppImageData image;

  /// The width and height of the tile.
  final double side;

  /// The corner radius of the tile and of its image.
  final BorderRadius borderRadius;

  /// Called with [image] when the tile is tapped.
  final OnChanged<AppImageData> onSelect;

  /// Creates a [_GtTemplateTile].
  const _GtTemplateTile({
    required this.image,
    required this.side,
    required this.borderRadius,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // A card expands to fill a Wrap's width, so the square is set here.
    return SizedBox.square(
      dimension: side,
      child: GtCard(
        onPressed: () => onSelect(image),
        semanticsLabel: image.name,
        borderRadius: borderRadius,
        padding: .zero,
        margin: .zero,
        child: ClipRRect(
          borderRadius: borderRadius,
          child: GtImage(
            image: image,
            width: side,
            height: side,
            fit: .cover,
            isDecorative: true,
          ),
        ),
      ),
    );
  }
}

/// The square tile that starts an upload instead of choosing a template.
class _GtUploadTile extends GtStatelessWidget {
  /// The width and height of the tile.
  final double side;

  /// Called when the tile is tapped.
  final OnPressed onPressed;

  /// Creates a [_GtUploadTile].
  const _GtUploadTile({required this.side, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = 'upload'.ctr();

    return SizedBox.square(
      dimension: side,
      child: GtCard(
        onPressed: onPressed,
        semanticsLabel: label,
        color: palette.bg.weak,
        borderRadius: context.borderRadiusMd,
        padding: .zero,
        margin: .zero,
        child: Column(
          mainAxisAlignment: .center,
          spacing: context.spacingXs,
          children: [
            GtIcon.withColor(
              GtIcons.image,
              size: context.dp(18.px),
              color: palette.icon.strong,
            ),
            GtText(
              label,
              style: context.textStyles.labelXs(
                weight: .w600,
                color: palette.text.strong,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
