import 'package:flutter/material.dart';
import 'package:gallery/lib.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'GtStepSheet', type: GtStepSheet)
Widget playgroundGtStepSheetUseCase(BuildContext context) {
  return const _StepSheetPreview();
}

class _StepSheetPreview extends StatefulWidget {
  const _StepSheetPreview();

  @override
  State<_StepSheetPreview> createState() => _StepSheetPreviewState();
}

class _StepSheetPreviewState extends State<_StepSheetPreview>
    with GtBottomSheetMixin {
  @override
  Widget build(BuildContext context) {
    final isDismissable = context.knobs.boolean(
      label: 'Dismissable',
      initialValue: true,
    );
    final canDragToClose = context.knobs.boolean(
      label: 'Drag to close',
      initialValue: true,
    );

    return GtWidgetDocPage(
      title: 'GtStepSheet',
      description:
          'A floating sheet that walks through a flow one step at a time, '
          'following the height of each step. Mix GtBottomSheetMixin into your '
          'State class and call showStepSheet.',
      code: '''
showStepSheet<bool>(
  context,
  initialStep: GtSheetStep(
    title: 'Card limit',
    builder: (controller) => LimitForm(
      onContinue: () => controller.push(
        GtSheetStep(
          title: 'Review',
          builder: (controller) => LimitReview(
            // Forgets the form, so the user cannot go back and resend it.
            onConfirm: () => controller.replaceAll(doneStep),
          ),
        ),
      ),
    ),
  ),
);
''',
      accessibilityNotes: const [
        'The new title is announced each time the step changes.',
        'Steps change without animation when the platform asks for reduced '
            'motion.',
      ],
      child: GtRaisedButton(
        text: 'Change card limit',
        onPressed: () {
          showStepSheet<void>(
            context,
            isDismissable: isDismissable,
            canDragToClose: canDragToClose,
            useRootNavigator: false,
            initialStep: GtSheetStep(
              title: 'Card limit',
              builder: (controller) => _LimitFormStep(controller),
            ),
          );
        },
      ),
    );
  }
}

class _LimitFormStep extends StatelessWidget {
  final GtStepSheetController controller;

  const _LimitFormStep(this.controller);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.insets.allDp(16.px),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: context.spacingLg,
        children: [
          const GtTextField(label: 'Daily limit', hintText: '₦0.00'),
          const GtTextField(label: 'Reason', hintText: 'Optional'),
          const GtInfoListTile('Current limit', text: '₦500,000.00'),
          const GtInfoListTile('Highest limit', text: '₦5,000,000.00'),
          GtRaisedButton(
            text: 'Continue',
            onPressed: () => controller.push(
              GtSheetStep(
                title: 'Review',
                builder: (controller) => _LimitReviewStep(controller),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitReviewStep extends StatelessWidget {
  final GtStepSheetController controller;

  const _LimitReviewStep(this.controller);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.insets.allDp(16.px),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: context.spacingLg,
        children: [
          GtText(
            'Your new limit applies to card payments from today.',
            style: context.textStyles.bodyM(),
            textAlign: .center,
          ),
          GtRaisedButton(
            text: 'Confirm',
            onPressed: () => controller.replaceAll(
              GtSheetStep(
                title: 'Limit changed',
                builder: (_) => const _LimitDoneStep(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitDoneStep extends StatelessWidget {
  const _LimitDoneStep();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.insets.allDp(16.px),
      child: GtStatusState.success(
        title: 'All set',
        subtitle: 'Your card limit was changed.',
        actionLabel: 'Done',
        onActionPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
