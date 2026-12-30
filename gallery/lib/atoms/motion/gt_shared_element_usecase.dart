import 'package:flutter/material.dart';
import 'package:gallery/lib.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const List<(String, String)> _people = [
  ('Frances Nkatie', 'GTBank'),
  ('Alex Lobaloba', 'Access Bank'),
  ('Tolu Adeyemi', 'Zenith Bank'),
];

@widgetbook.UseCase(name: 'Shared element', type: GtSharedElement)
Widget playgroundGtSharedElementUseCase(BuildContext context) {
  return const GtWidgetDocPage(
    title: 'GtSharedElement',
    description:
        'Tap a person to see their avatar travel to the next page, then go '
        'back or swipe from the left edge.',
    code: '''
// On both pages, with a tag that is unique on each
GtSharedElement(
  tag: ('beneficiary', beneficiary.id),
  child: GtTransactionLeading(beneficiary.name, isDecorative: true),
)
''',
    accessibilityNotes: [
      'Nothing travels when the platform asks for reduced motion.',
      'The travelling copy is hidden from screen readers.',
    ],
    child: _SharedElementPreview(),
  );
}

class _SharedElementPreview extends StatefulWidget {
  const _SharedElementPreview();

  @override
  State<_SharedElementPreview> createState() => _SharedElementPreviewState();
}

class _SharedElementPreviewState extends State<_SharedElementPreview> {
  final HeroController _heroController =
      MaterialApp.createMaterialHeroController();

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: ClipRect(
        child: HeroControllerScope(
          controller: _heroController,
          child: Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const _PeoplePage()),
          ),
        ),
      ),
    );
  }
}

class _PeoplePage extends StatelessWidget {
  const _PeoplePage();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.bg.white,
      child: Column(
        children: [
          for (final (name, bank) in _people)
            GtInkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _PersonPage(name: name, bank: bank),
                ),
              ),
              child: Padding(
                padding: context.insets.symmetricDp(vertical: 12.px),
                child: Row(
                  spacing: context.spacingBase,
                  children: [
                    GtSharedElement(
                      tag: ('person', name),
                      child: GtTransactionLeading(
                        name,
                        size: 38,
                        isDecorative: true,
                      ),
                    ),
                    Expanded(
                      child: GtText(name, style: context.textStyles.labelS()),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PersonPage extends StatelessWidget {
  final String name;
  final String bank;

  const _PersonPage({required this.name, required this.bank});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.bg.white,
      child: Column(
        spacing: context.spacingLg,
        children: [
          const GtBackButton(),
          GtSharedElement(
            tag: ('person', name),
            child: GtTransactionLeading(name, size: 96, isDecorative: true),
          ),
          GtText(name, style: context.textStyles.h6()),
          GtText(bank, style: context.textStyles.bodyS()),
        ],
      ),
    );
  }
}
