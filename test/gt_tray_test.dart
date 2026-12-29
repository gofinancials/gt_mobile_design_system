import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/test_app_config.dart';

const _screen = Size(375, 812);
const _collapsed = 140.0;
const _expanded = 600.0;

void main() {
  setUpAll(registerTestAppConfig);

  late GtTrayController controller;
  late FocusNode buttonFocus;
  late FocusNode fieldFocus;
  late int hostTaps;

  setUp(() {
    controller = GtTrayController();
    buttonFocus = FocusNode();
    fieldFocus = FocusNode();
    hostTaps = 0;
  });
  tearDown(() {
    controller.dispose();
    buttonFocus.dispose();
    fieldFocus.dispose();
  });

  Widget app({
    ValueNotifier<int>? changingRows,
    int rows = 40,
    bool isDismissible = false,
    bool showScrim = true,
    bool reduceMotion = false,
    bool ownController = false,
    bool pageCanPop = true,
    double? expandedExtent = _expanded,
  }) {
    return GtThemeProvider(
      theme: kPersonalTheme,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: const Text('Home'),
        initialRoute: '/tray',
        routes: {
          '/tray': (_) => Scaffold(
            body: Stack(
              children: [
                PopScope(canPop: pageCanPop, child: const SizedBox()),
                Column(
                  children: [
                    const SizedBox(height: 40),
                    TextButton(
                      focusNode: buttonFocus,
                      onPressed: () => hostTaps++,
                      child: const Text('Host'),
                    ),
                    TextField(focusNode: fieldFocus),
                  ],
                ),
                GtTray(
                  label: 'Recent transactions',
                  controller: ownController ? null : controller,
                  collapsedExtent: _collapsed,
                  expandedExtent: expandedExtent,
                  isDismissible: isDismissible,
                  showScrim: showScrim,
                  header: const SizedBox(
                    key: ValueKey('header'),
                    height: 40,
                    child: Text('Header'),
                  ),
                  builder: (scrollController) => ValueListenableBuilder(
                    valueListenable: changingRows ?? ValueNotifier(rows),
                    builder: (_, count, _) => ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.zero,
                      itemCount: count,
                      itemBuilder: (_, index) => SizedBox(
                        height: 50,
                        child: TextButton(
                          onPressed: () {},
                          child: Text('Row $index'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        },
      ),
    );
  }

  Future<void> pumpTray(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  Finder part(String name) =>
      find.byWidgetPredicate((widget) => '${widget.runtimeType}' == name);

  double height(WidgetTester tester) =>
      _screen.height - tester.getRect(part('_GtTraySurface')).top;

  double scrolled(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      )
      .position
      .pixels;

  /// Drags slowly enough to be released with no speed.
  Future<void> slowDrag(WidgetTester tester, Finder from, double up) async {
    final gesture = await tester.startGesture(tester.getCenter(from));
    await gesture.moveBy(Offset(0, up > 0 ? -20 : 20));
    await gesture.moveBy(Offset(0, up > 0 ? 20 - up : -up - 20));
    await tester.pump(const Duration(seconds: 1));
    await gesture.moveBy(Offset.zero, timeStamp: const Duration(seconds: 1));
    await gesture.up(timeStamp: const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  final header = find.byKey(const ValueKey('header'));
  final firstRow = find.text('Row 0');

  group('GtTray position', () {
    testWidgets('starts at the state its controller holds', (tester) async {
      await pumpTray(tester, app());
      expect(height(tester), _collapsed);

      controller.dispose();
      controller = GtTrayController(initialState: .expanded);
      await pumpTray(tester, const SizedBox());
      await pumpTray(tester, app());
      expect(height(tester), _expanded);
      expect(controller.progress.value, 1);
    });

    testWidgets('follows its controller', (tester) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pumpAndSettle();
      expect(height(tester), _expanded);

      controller.collapse();
      await tester.pumpAndSettle();
      expect(height(tester), _collapsed);

      controller.dismiss();
      await tester.pumpAndSettle();
      expect(part('_GtTraySurface'), findsNothing);

      controller.collapse();
      await tester.pumpAndSettle();
      expect(height(tester), _collapsed);
    });

    testWidgets('works with a controller of its own', (tester) async {
      await pumpTray(tester, app(ownController: true));
      await tester.tap(part('_GtTrayHandle'));
      await tester.pumpAndSettle();
      expect(height(tester), _expanded);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('adds the bottom inset and fits a short page', (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      await pumpTray(tester, app(expandedExtent: 2000));
      expect(height(tester), _collapsed + 34);

      controller.expand();
      await tester.pumpAndSettle();
      expect(height(tester), _screen.height);

      tester.view.physicalSize = const Size(812, 375);
      await tester.pumpAndSettle();
      expect(tester.getRect(part('_GtTraySurface')).top, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('GtTray drag', () {
    testWidgets('tracks the finger exactly', (tester) async {
      await pumpTray(tester, app());
      final gesture = await tester.startGesture(tester.getCenter(header));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      final start = height(tester);
      await gesture.moveBy(const Offset(0, -100));
      await tester.pump();
      expect(height(tester) - start, closeTo(100, .01));
      await gesture.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(height(tester) - start, closeTo(40, .01));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    for (final (name, area) in [('header', header), ('content', firstRow)]) {
      testWidgets('a slow drag by the $name goes to the nearest state', (
        tester,
      ) async {
        await pumpTray(tester, app());
        await slowDrag(tester, area, 150);
        expect(controller.value, GtTrayState.collapsed);
        expect(height(tester), _collapsed);

        await slowDrag(tester, area, 320);
        expect(controller.value, GtTrayState.expanded);
        expect(height(tester), _expanded);

        await slowDrag(tester, area, -150);
        expect(controller.value, GtTrayState.expanded);

        await slowDrag(tester, area, -320);
        expect(controller.value, GtTrayState.collapsed);
        expect(height(tester), _collapsed);
      });

      testWidgets('a fling by the $name wins whatever the distance', (
        tester,
      ) async {
        await pumpTray(tester, app());
        await tester.fling(area, const Offset(0, -60), 1500);
        await tester.pumpAndSettle();
        expect(height(tester), _expanded);

        await tester.fling(area, const Offset(0, 60), 1500);
        await tester.pumpAndSettle();
        expect(height(tester), _collapsed);
      });
    }

    testWidgets('never leaves its limits while settling', (tester) async {
      await pumpTray(tester, app());
      await tester.fling(header, const Offset(0, -300), 6000);
      for (int frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(height(tester), inInclusiveRange(_collapsed, _expanded));
        expect(controller.progress.value, inInclusiveRange(0, 1));
      }
      await tester.pumpAndSettle();
      expect(height(tester), _expanded);
    });

    testWidgets('can be caught while settling', (tester) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      final gesture = await tester.startGesture(tester.getCenter(header));
      await tester.pump();
      final caught = height(tester);
      expect(caught, inExclusiveRange(_collapsed, _expanded));
      await tester.pump(const Duration(milliseconds: 300));
      expect(height(tester), caught);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(height(tester), anyOf(_collapsed, _expanded));
    });

    testWidgets('content caught while settling still comes to rest', (
      tester,
    ) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final gesture = await tester.startGesture(tester.getCenter(firstRow));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(height(tester), anyOf(_collapsed, _expanded));
    });

    testWidgets('leaves the page only when dismissible', (tester) async {
      await pumpTray(tester, app());
      await tester.fling(header, const Offset(0, 100), 1500);
      await tester.pumpAndSettle();
      expect(height(tester), _collapsed);

      await tester.pumpWidget(const SizedBox());
      await pumpTray(tester, app(isDismissible: true));
      await tester.fling(header, const Offset(0, 100), 1500);
      await tester.pumpAndSettle();
      expect(controller.value, GtTrayState.dismissed);
      expect(part('_GtTraySurface'), findsNothing);
    });

    testWidgets('one long drag can go from expanded to dismissed', (
      tester,
    ) async {
      await pumpTray(tester, app(isDismissible: true));
      controller.expand();
      await tester.pumpAndSettle();
      await slowDrag(tester, header, -580);
      expect(controller.value, GtTrayState.dismissed);
    });
  });

  group('GtTray scrolling', () {
    testWidgets('one drag opens the tray and then scrolls, and back', (
      tester,
    ) async {
      await pumpTray(tester, app());
      final gesture = await tester.startGesture(tester.getCenter(firstRow));
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      final slop = height(tester) - _collapsed;

      await gesture.moveBy(const Offset(0, -500));
      await tester.pump();
      expect(height(tester), _expanded);
      expect(
        scrolled(tester),
        closeTo(500 + slop - (_expanded - _collapsed), .01),
      );

      await gesture.moveBy(Offset(0, scrolled(tester)));
      await tester.pump();
      expect(scrolled(tester), 0);
      expect(height(tester), _expanded);

      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      expect(height(tester), closeTo(_expanded - 100, .01));
      expect(scrolled(tester), 0);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a fling in scrolled content scrolls it, not the tray', (
      tester,
    ) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pumpAndSettle();
      await tester.fling(find.text('Row 5'), const Offset(0, -200), 2000);
      await tester.pumpAndSettle();
      expect(scrolled(tester), greaterThan(200));
      expect(height(tester), _expanded);
    });

    testWidgets('content too short to scroll still drags the tray', (
      tester,
    ) async {
      await pumpTray(tester, app(rows: 1));
      await tester.fling(firstRow, const Offset(0, -60), 1500);
      await tester.pumpAndSettle();
      expect(height(tester), _expanded);
      await tester.fling(firstRow, const Offset(0, 60), 1500);
      await tester.pumpAndSettle();
      expect(height(tester), _collapsed);
    });

    testWidgets('content that changes length leaves the tray where it is', (
      tester,
    ) async {
      final rows = ValueNotifier(40);
      addTearDown(rows.dispose);
      await pumpTray(tester, app(changingRows: rows));
      controller.expand();
      await tester.pumpAndSettle();
      await tester.fling(find.text('Row 5'), const Offset(0, -400), 2000);
      await tester.pumpAndSettle();
      rows.value = 2;
      await tester.pumpAndSettle();
      expect(height(tester), _expanded);
      expect(scrolled(tester), 0);
    });
  });

  group('GtTray as a modal', () {
    testWidgets('leaves the page free while collapsed', (tester) async {
      await pumpTray(tester, app());
      await tester.tap(find.text('Host'));
      expect(hostTaps, 1);
    });

    testWidgets('a tap outside collapses it and does not reach the page', (
      tester,
    ) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Host'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(hostTaps, 0);
      expect(height(tester), _collapsed);
    });

    testWidgets('without a scrim the page stays free while expanded', (
      tester,
    ) async {
      await pumpTray(tester, app(showScrim: false));
      controller.expand();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Host'));
      expect(hostTaps, 1);
      expect(height(tester), _expanded);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('back collapses it before leaving the page', (tester) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(height(tester), _collapsed);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('stays dismissed when the page itself refuses to go back', (
      tester,
    ) async {
      await pumpTray(tester, app(pageCanPop: false));
      controller.dismiss();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(controller.value, GtTrayState.dismissed);
    });

    testWidgets('takes focus, and Escape gives it back', (tester) async {
      await pumpTray(tester, app());
      buttonFocus.requestFocus();
      await tester.pump();
      controller.expand();
      await tester.pumpAndSettle();
      expect(buttonFocus.hasFocus, isFalse);

      for (int tab = 0; tab < 6; tab++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(buttonFocus.hasFocus, isFalse);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(height(tester), _collapsed);
      expect(buttonFocus.hasFocus, isTrue);
    });

    testWidgets('drops the keyboard and does not raise it again', (
      tester,
    ) async {
      await pumpTray(tester, app());
      await tester.showKeyboard(find.byType(TextField));
      controller.expand();
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      controller.collapse();
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('GtTray accessibility', () {
    testWidgets('its handle names it, says if it is open, and toggles it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpTray(tester, app());
      final handle = find.semantics.byLabel('Recent transactions');
      expect(handle, isSemantics(hasExpandedState: true, isExpanded: false));

      tester.semantics.tap(handle);
      await tester.pumpAndSettle();
      expect(height(tester), _expanded);
      expect(handle, isSemantics(hasExpandedState: true, isExpanded: true));
      semantics.dispose();
    });

    testWidgets('hides the page while it is a modal, and itself when gone', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpTray(tester, app(isDismissible: true));
      expect(find.semantics.byLabel('Host'), findsOne);

      controller.expand();
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Host'), findsNothing);
      expect(find.semantics.byLabel('Row 0'), findsOne);

      controller.dismiss();
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Host'), findsOne);
      expect(find.semantics.byLabel('Row 0'), findsNothing);
      expect(find.semantics.byLabel('Recent transactions'), findsNothing);
      semantics.dispose();
    });

    testWidgets('content below the page takes no focus while collapsed', (
      tester,
    ) async {
      await pumpTray(tester, app());
      final row = Focus.of(tester.element(find.text('Row 1')));
      row.requestFocus();
      await tester.pump();
      expect(row.hasFocus, isFalse);
    });

    testWidgets('moves at once when motion is reduced', (tester) async {
      await pumpTray(tester, app(reduceMotion: true));
      controller.expand();
      await tester.pump();
      expect(height(tester), _expanded);

      final gesture = await tester.startGesture(tester.getCenter(header));
      await gesture.moveBy(const Offset(0, 30));
      await gesture.moveBy(const Offset(0, 300));
      await tester.pump();
      expect(height(tester), inExclusiveRange(_collapsed, _expanded));
      await gesture.up();
      await tester.pump();
      expect(height(tester), _collapsed);
      await tester.pumpAndSettle();
    });

    testWidgets('can be removed while moving', (tester) async {
      await pumpTray(tester, app());
      controller.expand();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(const SizedBox());
      controller.collapse();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
