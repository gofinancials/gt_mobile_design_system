import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/test_app_config.dart';

const _tall = 400.0;
const _short = 120.0;

/// Opens a three-step flow: a tall form, a short review and a result.
class _Opener extends StatelessWidget with GtBottomSheetMixin {
  final ValueChanged<GtStepSheetController>? onController;
  final ValueChanged<String?>? onClosed;

  const _Opener({this.onController, this.onClosed});

  GtSheetStep get _result => GtSheetStep(
    title: 'Result',
    builder: (_) => Builder(
      builder: (context) => SizedBox(
        height: 200,
        child: TextButton(
          onPressed: () => Navigator.of(context).pop('paid'),
          child: const Text('Done'),
        ),
      ),
    ),
  );

  GtSheetStep get _review => GtSheetStep(
    title: 'Review',
    builder: (controller) => SizedBox(
      key: const ValueKey('review'),
      height: _short,
      child: TextButton(
        onPressed: () => controller.replaceAll(_result),
        child: const Text('Send'),
      ),
    ),
  );

  GtSheetStep get _form => GtSheetStep(
    title: 'Form',
    builder: (controller) {
      onController?.call(controller);
      return SizedBox(
        key: const ValueKey('form'),
        height: _tall,
        child: Column(
          children: [
            const TextField(),
            TextButton(
              onPressed: () => controller.push(_review),
              child: const Text('Next'),
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () async {
        final result = await showStepSheet<String>(context, initialStep: _form);
        onClosed?.call(result);
      },
      child: const Text('Open'),
    );
  }
}

void main() {
  setUpAll(registerTestAppConfig);

  const bothPlatforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  Future<void> openSheet(
    WidgetTester tester, {
    _Opener opener = const _Opener(),
    bool reduceMotion = false,
    Size size = const Size(375, 812),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      GtThemeProvider(
        theme: kPersonalTheme,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: Scaffold(body: Center(child: opener)),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Rect cardRect(WidgetTester tester) {
    final white = tester.element(find.byType(GtModalAppBar)).palette.bg.white;
    return tester.getRect(
      find
          .ancestor(
            of: find.byType(GtModalAppBar),
            matching: find.byWidgetPredicate((widget) {
              if (widget is! DecoratedBox) return false;
              final decoration = widget.decoration;
              return decoration is BoxDecoration &&
                  decoration.color == white &&
                  decoration.borderRadius != null;
            }),
          )
          .first,
    );
  }

  Future<void> goToReview(WidgetTester tester) async {
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  group('GtStepSheet', () {
    testWidgets('fits its height to the step and stays on the bottom', (
      tester,
    ) async {
      await openSheet(tester);
      final form = cardRect(tester);

      await goToReview(tester);
      final review = cardRect(tester);

      expect(find.text('REVIEW'), findsOneWidget);
      expect(form.height - review.height, closeTo(_tall - _short, 1));
      expect(review.bottom, form.bottom);
    }, variant: bothPlatforms);

    testWidgets('shrinks steadily to a shorter step, with no late drop', (
      tester,
    ) async {
      await openSheet(tester);
      final heights = [cardRect(tester).height];

      await tester.tap(find.text('Next'));
      await tester.pump();
      for (int frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        heights.add(cardRect(tester).height);
      }

      for (int index = 1; index < heights.length; index++) {
        final drop = heights[index - 1] - heights[index];
        expect(drop, greaterThanOrEqualTo(-.01));
        expect(drop, lessThan((_tall - _short) / 4));
      }
      expect(heights.first - heights.last, closeTo(_tall - _short, 1));
    });

    testWidgets('keeps what was typed when coming back to a step', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), '5000');
      await goToReview(tester);

      expect(tester.testTextInput.isVisible, isFalse);

      await tester.tap(find.byType(GtBackButton));
      await tester.pumpAndSettle();

      expect(find.text('FORM'), findsOneWidget);
      expect(find.text('5000'), findsOneWidget);
      expect(find.byType(GtBackButton), findsNothing);
    });

    testWidgets('system back steps back, then closes from the first step', (
      tester,
    ) async {
      await openSheet(tester);
      await goToReview(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('FORM'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(GtModalAppBar), findsNothing);
    });

    testWidgets('a tap outside steps back instead of discarding the flow', (
      tester,
    ) async {
      await openSheet(tester);
      await goToReview(tester);

      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();
      expect(find.text('FORM'), findsOneWidget);

      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();
      expect(find.byType(GtModalAppBar), findsNothing);
    });

    testWidgets('the close button and a drag close it from a later step', (
      tester,
    ) async {
      await openSheet(tester);
      await goToReview(tester);
      await tester.tap(find.byType(GtCancelButton));
      await tester.pumpAndSettle();
      expect(find.byType(GtModalAppBar), findsNothing);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await goToReview(tester);
      await tester.fling(find.text('REVIEW'), const Offset(0, 300), 1500);
      await tester.pumpAndSettle();
      expect(find.byType(GtModalAppBar), findsNothing);
    });

    testWidgets('replaceAll leaves nothing to go back to, and returns the '
        'result', (tester) async {
      String? result;
      await openSheet(
        tester,
        opener: _Opener(onClosed: (value) => result = value),
      );
      await goToReview(tester);
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(find.text('RESULT'), findsOneWidget);
      expect(find.byType(GtBackButton), findsNothing);
      expect(
        find.byKey(const ValueKey('form'), skipOffstage: false),
        findsNothing,
      );

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(result, 'paid');
    });

    testWidgets('a double tap moves on only once', (tester) async {
      late GtStepSheetController controller;
      await openSheet(
        tester,
        opener: _Opener(onController: (value) => controller = value),
      );
      final next = tester.getCenter(find.text('Next'));
      await tester.tapAt(next);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(next);
      await tester.pumpAndSettle();

      expect(controller.steps, hasLength(2));
    });

    testWidgets('a double tap on the last action leaves the result open', (
      tester,
    ) async {
      await openSheet(tester);
      await goToReview(tester);
      await tester.tap(find.text('Send'));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();

      expect(find.text('RESULT'), findsOneWidget);
    });

    testWidgets('survives going back while a step is still coming in', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.enterText(find.byType(TextField), '5000');
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byType(GtBackButton));
      await tester.pumpAndSettle();

      expect(find.text('FORM'), findsOneWidget);
      expect(find.text('5000'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('review'), skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('a controller call after the sheet closes does nothing', (
      tester,
    ) async {
      late GtStepSheetController controller;
      await openSheet(
        tester,
        opener: _Opener(onController: (value) => controller = value),
      );
      await tester.tap(find.byType(GtCancelButton));
      await tester.pumpAndSettle();

      controller.push(
        GtSheetStep(title: 'Late', builder: (_) => const SizedBox()),
      );
      controller.back();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('changes step at once when motion is reduced', (tester) async {
      await openSheet(tester, reduceMotion: true);
      final form = cardRect(tester).height;
      await tester.enterText(find.byType(TextField), '5000');

      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(form - cardRect(tester).height, closeTo(_tall - _short, 1));

      await tester.tap(find.byType(GtBackButton));
      await tester.pump();
      expect(cardRect(tester).height, form);
      expect(find.text('5000'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('review'), skipOffstage: false),
        findsNothing,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('keeps a step clear of the keyboard', (tester) async {
      await openSheet(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byType(SingleChildScrollView)).bottom,
        lessThanOrEqualTo(812 - 300),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrolls a step too tall for a short screen', (tester) async {
      await openSheet(tester, size: const Size(375, 420));
      expect(tester.takeException(), isNull);
      expect(cardRect(tester).height, lessThanOrEqualTo(420 * .9));
    });

    testWidgets('hides earlier steps from screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await openSheet(tester);
      await goToReview(tester);

      expect(find.semantics.byLabel('Next'), findsNothing);
      expect(find.semantics.byLabel('Send'), findsOne);
      semantics.dispose();
    });

    testWidgets('opens as a dialog on a wide screen', (tester) async {
      await openSheet(tester, size: const Size(1280, 900));
      final form = cardRect(tester).height;
      await goToReview(tester);
      expect(form - cardRect(tester).height, closeTo(_tall - _short, 1));
    });
  });
}
