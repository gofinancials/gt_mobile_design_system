import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/semantics_matchers.dart';
import 'helpers/test_app_config.dart';

class _Row extends Identifiable {
  const _Row(String uuid) : super(uuid: uuid);
}

class _ModalOpener extends StatelessWidget with GtBottomModalMixin {
  const _ModalOpener();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => showBottomModal(context, title: 'Done'),
      child: const Text('Open'),
    );
  }
}

GtLessonSlideData _slide(String title) {
  return GtLessonSlideData.withText(
    title: title,
    header: GtLessonSlideHeader(title: title, subTitle: 'Sub $title'),
    data: 'Body copy for $title, long enough to give the slide a duration.',
  );
}

void main() {
  setUpAll(registerTestAppConfig);

  /// Pumps [child] as a whole screen, with a screen reader running when
  /// [accessibleNavigation] is set.
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget child, {
    bool accessibleNavigation = false,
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
        child: MaterialApp(home: child),
      ),
    );
  }

  /// The id of the custom action labelled [label] on [node].
  int? actionId(SemanticsNode node, String label) {
    final data = node.getSemanticsData();
    for (final id in data.customSemanticsActionIds ?? const <int>[]) {
      if (CustomSemanticsAction.getAction(id)?.label == label) return id;
    }
    return null;
  }

  /// The semantics node holding a custom action labelled [label].
  SemanticsNode nodeWithAction(WidgetTester tester, String label) {
    SemanticsNode? found;
    void visit(SemanticsNode node) {
      if (actionId(node, label) != null) found ??= node;
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(semanticsOwnerOf(tester).rootSemanticsNode!);
    expect(found, isNotNull, reason: 'no node offers "$label"');
    return found!;
  }

  void perform(WidgetTester tester, SemanticsNode node, String label) {
    semanticsOwnerOf(tester).performAction(
      node.id,
      SemanticsAction.customAction,
      actionId(node, label),
    );
  }

  group('GtLessonSlides', () {
    testWidgets('offers previous, next and pause as named actions', (
      tester,
    ) async {
      final controller = GtLessonslideController(
        slides: [_slide('ONE'), _slide('TWO'), _slide('THREE')],
      );
      addTearDown(controller.dispose);

      await withSemantics(tester, () async {
        await pumpScreen(
          tester,
          GtLessonSlides(
            controller: controller,
            onCancel: () {},
            onCompleted: () {},
          ),
          accessibleNavigation: true,
        );
        await tester.pump();

        expect(find.bySemanticsLabel('Slide 1 of 3'), findsOneWidget);

        perform(tester, nodeWithAction(tester, 'Next slide'), 'Next slide');
        await tester.pump();
        expect(controller.currentIndex, 1);
        expect(find.bySemanticsLabel('Slide 2 of 3'), findsOneWidget);

        perform(
          tester,
          nodeWithAction(tester, 'Previous slide'),
          'Previous slide',
        );
        await tester.pump();
        expect(controller.currentIndex, 0);

        perform(tester, nodeWithAction(tester, 'Pause'), 'Pause');
        await tester.pump();
        nodeWithAction(tester, 'Resume');
      });
    });

    testWidgets('a timed slide waits while a screen reader is running', (
      tester,
    ) async {
      final controller = GtLessonslideController(
        slides: [_slide('ONE'), _slide('TWO')],
      );
      addTearDown(controller.dispose);

      await pumpScreen(
        tester,
        GtLessonSlides(
          controller: controller,
          onCancel: () {},
          onCompleted: () {},
        ),
        accessibleNavigation: true,
      );
      await tester.pump(const Duration(minutes: 2));

      expect(controller.currentIndex, 0);
    });
  });

  testWidgets('GtDots name the position by default', (tester) async {
    await withSemantics(tester, () async {
      await pumpScreen(tester, const Scaffold(body: GtDots(1, length: 4)));

      expect(find.bySemanticsLabel('Slide 2 of 4'), findsOneWidget);
    });
  });

  testWidgets('a bottom modal is dismissed, not scrolled, by a screen reader', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await pumpScreen(
        tester,
        const Scaffold(body: Center(child: _ModalOpener())),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final owner = semanticsOwnerOf(tester);
      SemanticsNode? dismissible;
      var scrolls = false;
      void visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        if (data.hasAction(SemanticsAction.dismiss)) dismissible ??= node;
        if (data.hasAction(SemanticsAction.scrollUp) ||
            data.hasAction(SemanticsAction.scrollDown)) {
          scrolls = true;
        }
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(owner.rootSemanticsNode!);
      expect(scrolls, isFalse);
      expect(dismissible, isNotNull);

      owner.performAction(dismissible!.id, SemanticsAction.dismiss);
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsNothing);
    });
  });

  testWidgets('GtTooltipWrapper is a named button that holds focus', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await pumpScreen(
        tester,
        const Scaffold(
          body: Center(
            child: GtTooltipWrapper(
              tooltipTitle: 'Transfer limit',
              tooltipMessage: 'The most you can send in a day.',
              child: GtIcon(GtIcons.circleInfo),
            ),
          ),
        ),
      );
      await tester.pump();

      expectSemantics(
        tester,
        find.bySemanticsLabel('Transfer limit'),
        isButton: true,
        hasTapAction: true,
      );

      final node = semanticsNodeOf(
        tester,
        find.bySemanticsLabel('Transfer limit'),
      );
      semanticsOwnerOf(tester).performAction(node.id, SemanticsAction.tap);
      await tester.pumpAndSettle();

      expect(find.text('The most you can send in a day.'), findsOneWidget);
      // The page behind is blocked, so its trigger is no longer reachable.
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.getSemanticsData().label == 'Transfer limit' &&
              node.getSemanticsData().flagsCollection.isButton,
        ),
        findsNothing,
      );
    });
  });

  testWidgets('GtInfiniteListView offers a refresh action', (tester) async {
    var refreshed = 0;
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await withSemantics(tester, () async {
      await pumpScreen(
        tester,
        Scaffold(
          body: GtInfiniteListView<String>(
            data: PaginatedData(
              page: 1,
              pages: 1,
              limit: 20,
              updatedAt: DateTime(2026),
              data: List.generate(20, (i) => _Row('$i')),
            ),
            controller: controller,
            onRefresh: () async => refreshed++,
            onScrollEnd: (_) async {},
            child: ListView.builder(
              controller: controller,
              itemCount: 20,
              itemBuilder: (_, i) => GtText('Row $i'),
            ),
          ),
        ),
      );
      await tester.pump();

      perform(tester, nodeWithAction(tester, 'Refresh'), 'Refresh');
      await tester.pumpAndSettle();
      expect(refreshed, 1);
    });
  });

  testWidgets('GtMediaPlayerSlider seeks by ten seconds', (tester) async {
    final seeks = <Duration>[];
    await withSemantics(tester, () async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: GtMediaPlayerSlider(
              state: MediaPlayerState.ready,
              position: const Duration(seconds: 12),
              duration: const Duration(seconds: 90),
              onSeek: seeks.add,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final finder = find.semantics.byPredicate(
        (node) => node.getSemanticsData().flagsCollection.isSlider,
      );
      expect(finder, findsOneWidget);
      final node = finder.evaluate().single;
      final data = node.getSemanticsData();
      expect(data.value, '00:12 of 01:30');
      expect(data.increasedValue, '00:22 of 01:30');

      final owner = semanticsOwnerOf(tester);
      owner.performAction(node.id, SemanticsAction.increase);
      owner.performAction(node.id, SemanticsAction.decrease);
      expect(seeks, [const Duration(seconds: 22), const Duration(seconds: 2)]);
    });
  });

  testWidgets('GtLineChartArea summarises its data by default', (tester) async {
    await withSemantics(tester, () async {
      await pumpScreen(
        tester,
        Scaffold(
          body: GtLineChartArea([
            for (final (i, value) in [12, 48, 30].indexed)
              GtLineChartItem(
                value,
                date: DateTime(2026, i + 1),
                formatter: (v) => '₦$v',
              ),
          ], color: Colors.indigo),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.bySemanticsLabel(
          'Chart of 3 points, from ₦12 to ₦30. Lowest ₦12, highest ₦48',
        ),
        findsOneWidget,
      );
    });
  });
}
