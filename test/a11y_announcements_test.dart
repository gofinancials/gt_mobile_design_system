import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/semantics_matchers.dart';
import 'helpers/test_app_config.dart';

class _Item extends Identifiable {
  const _Item(String id) : super(uuid: id);
}

void main() {
  setUpAll(registerTestAppConfig);

  /// Pumps [child] in an app, with a screen reader running when
  /// [accessibleNavigation] is set.
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool accessibleNavigation = false,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (accessibleNavigation) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    await tester.pumpWidget(
      GtThemeProvider(
        theme: kPersonalTheme,
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 600));
    }
  }

  /// A button that runs [onPressed] with its own context.
  Widget trigger(void Function(BuildContext context) onPressed) {
    return Builder(
      builder: (context) => TextButton(
        onPressed: () => onPressed(context),
        child: const Text('Go'),
      ),
    );
  }

  group('GtToast', () {
    testWidgets('is a live region', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          trigger((context) => GtToast.of(context).show('Saved')),
        );
        await tester.tap(find.text('Go'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        final node = find.semantics.byPredicate(
          (node) =>
              node.getSemanticsData().flagsCollection.isLiveRegion &&
              node.mergeAllDescendantsIntoThisNode == false,
        );
        expect(node, findsWidgets);
        expect(find.bySemanticsLabel('Saved'), findsOneWidget);

        await tester.pump(const Duration(seconds: 3));
        expect(find.byType(GtToastOverlay), findsNothing);
      });
    });

    testWidgets('stays longer while a screen reader is running', (
      tester,
    ) async {
      await pump(
        tester,
        trigger((context) => GtToast.of(context).show('Saved')),
        accessibleNavigation: true,
      );
      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(GtToastOverlay), findsOneWidget);

      await tester.pump(const Duration(seconds: 6));
      expect(find.byType(GtToastOverlay), findsNothing);
    });
  });

  testWidgets('GtAlert stays until closed while a screen reader is running', (
    tester,
  ) async {
    await pump(
      tester,
      trigger(
        (context) => GtAlert.of(
          context,
        ).show('Payment failed', message: 'Try again later'),
      ),
      accessibleNavigation: true,
    );
    await tester.tap(find.text('Go'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 20));
    expect(find.textContaining('Try again later'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pump();
    expect(find.textContaining('Try again later'), findsNothing);
  });

  group('GtDotFormField', () {
    testWidgets('reads what it is for and how many digits are in', (
      tester,
    ) async {
      final controller = TextEditingController(text: '12');
      addTearDown(controller.dispose);
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtDotFormField(
            controller: controller,
            length: 6,
            semanticsLabel: 'Transaction PIN',
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Transaction PIN, 2 of 6 digits entered'),
          isLiveRegion: true,
        );

        controller.text = '123';
        await tester.pump();
        expect(
          find.bySemanticsLabel('Transaction PIN, 3 of 6 digits entered'),
          findsOneWidget,
        );
      });
    });

    testWidgets('speaks an error as it appears', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtDotFormField(
            controller: controller,
            length: 4,
            errorText: 'Wrong PIN',
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Wrong PIN'),
          isLiveRegion: true,
        );
      });
    });
  });

  testWidgets('GtAsyncStateBody speaks its error', (tester) async {
    await pump(
      tester,
      SizedBox(
        height: 400,
        child: GtAsyncStateBody(
          task: FutureListData<_Item>(
            error: const TaskError(message: 'Network unavailable'),
            updatedAt: DateTime(2026),
          ),
          errorTitle: 'Could not load',
          emptyDescription: 'Nothing here yet',
          builder: (_) => const SizedBox(),
        ),
      ),
    );

    expect(
      tester.takeAnnouncements(),
      contains(
        isAccessibilityAnnouncement(
          'Could not load. Network unavailable',
          assertiveness: Assertiveness.assertive,
        ),
      ),
    );
  });

  group('GtViewStateWidget', () {
    testWidgets('reads its title as a heading in its own case', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const GtViewStateWidget(title: 'No transactions yet'),
        );

        final data = semanticsDataOf(
          tester,
          find.bySemanticsLabel('No transactions yet'),
        );
        expect(data.flagsCollection.isHeader, isTrue);
        expect(data.headingLevel, 2);
        expect(tester.takeAnnouncements(), isEmpty);
      });
    });

    testWidgets('speaks itself when asked, without markup', (tester) async {
      await pump(
        tester,
        const GtViewStateWidget(
          title: 'No results',
          description: 'Try a <b>different</b> name',
          announceOnShow: true,
        ),
      );

      expect(
        tester.takeAnnouncements(),
        contains(
          isAccessibilityAnnouncement('No results. Try a different name'),
        ),
      );
    });
  });

  testWidgets('GtReceiptStatusPill is a live region in its own case', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        const GtReceiptStatusPill(
          status: GtReceiptStatusData(
            status: GtReceiptStatus.success,
            title: 'Successful',
          ),
        ),
      );

      expectSemantics(
        tester,
        find.bySemanticsLabel('Successful'),
        isLiveRegion: true,
      );
    });
  });

  group('progress', () {
    testWidgets('GtAnimatedProgress reports the value it heads to', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const GtAnimatedProgress(value: .6, semanticsLabel: 'Limit used'),
          settle: false,
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Limit used'),
          value: '60%',
        );
      });
    });

    testWidgets('a determinate GtSpinner reports its value', (tester) async {
      await withSemantics(tester, () async {
        await pump(tester, const GtSpinner(value: .4), settle: false);

        expect(
          find.semantics.byPredicate(
            (node) => node.getSemanticsData().value == '40%',
          ),
          findsOneWidget,
        );
      });
    });
  });
}
