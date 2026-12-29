import 'package:flutter/material.dart';
import 'package:gallery/lib.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'GtTray', type: GtTray)
Widget playgroundGtTrayUseCase(BuildContext context) {
  final isDismissible = context.knobs.boolean(
    label: 'Dismissible',
    initialValue: false,
  );
  final showScrim = context.knobs.boolean(label: 'Scrim', initialValue: true);
  final collapsedExtent = context.knobs.double.slider(
    label: 'Collapsed extent',
    initialValue: 140,
    min: 60,
    max: 240,
  );
  final expandedExtent = context.knobs.double.slider(
    label: 'Expanded extent',
    initialValue: 480,
    min: 260,
    max: 560,
  );
  final itemCount = context.knobs.int.slider(
    label: 'Rows',
    initialValue: 20,
    min: 1,
    max: 40,
  );

  return GtWidgetDocPage(
    title: 'GtTray',
    description:
        'A panel attached to the bottom of a page. Drag it anywhere, or tap '
        'its handle.',
    code: '''
Stack(
  children: [
    const PageContent(),
    GtTray(
      label: 'Recent transactions',
      controller: trayController,
      collapsedExtent: 140,
      header: const TransactionsHeader(),
      builder: (scrollController) => ListView(
        controller: scrollController,
        children: transactions,
      ),
    ),
  ],
)
''',
    accessibilityNotes: const [
      'Set label to what the tray holds. It is read on the handle, with '
          'whether the tray is expanded.',
      'The handle opens and closes the tray without a drag.',
      'With the scrim on, back, Escape and a tap outside collapse the tray.',
    ],
    child: _TrayPreview(
      isDismissible: isDismissible,
      showScrim: showScrim,
      collapsedExtent: collapsedExtent,
      expandedExtent: expandedExtent,
      itemCount: itemCount,
    ),
  );
}

class _TrayPreview extends StatefulWidget {
  final bool isDismissible;
  final bool showScrim;
  final double collapsedExtent;
  final double expandedExtent;
  final int itemCount;

  const _TrayPreview({
    required this.isDismissible,
    required this.showScrim,
    required this.collapsedExtent,
    required this.expandedExtent,
    required this.itemCount,
  });

  @override
  State<_TrayPreview> createState() => _TrayPreviewState();
}

class _TrayPreviewState extends State<_TrayPreview> {
  final GtTrayController _controller = GtTrayController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 580,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: context.palette.bg.weak,
                child: Padding(
                  padding: context.insets.allDp(16.px),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: context.spacingBase,
                    children: [
                      GtRaisedButton(
                        text: 'Expand',
                        onPressed: _controller.expand,
                      ),
                      GtRaisedButton(
                        text: 'Collapse',
                        variant: .secondary,
                        onPressed: _controller.collapse,
                      ),
                      GtRaisedButton(
                        text: 'Dismiss',
                        variant: .secondary,
                        onPressed: _controller.dismiss,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            GtTray(
              label: 'Recent transactions',
              controller: _controller,
              collapsedExtent: widget.collapsedExtent,
              expandedExtent: widget.expandedExtent,
              isDismissible: widget.isDismissible,
              showScrim: widget.showScrim,
              header: Padding(
                padding: context.insets.symmetricDp(
                  horizontal: 16.px,
                  vertical: 8.px,
                ),
                child: GtText(
                  'Recent transactions',
                  style: context.textStyles.h6(),
                ),
              ),
              builder: (scrollController) => ListView.builder(
                controller: scrollController,
                padding: context.insets.symmetricDp(horizontal: 16.px),
                itemCount: widget.itemCount,
                itemBuilder: (_, index) => GtTransactionListTile(
                  'Frances Nkatie ${index + 1}',
                  subtitle: 'Today',
                  amount: 2500 * (index + 1),
                  isDebit: index.isEven,
                  onTap: () {},
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
