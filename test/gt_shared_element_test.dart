import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/test_app_config.dart';

const _listKey = ValueKey('list_item');
const _detailKey = ValueKey('detail_item');
const _tag = ('transaction', 'REF-1');

/// Records the primary colour of the theme it is drawn under.
class _Item extends StatelessWidget {
  final double size;
  final List<Color>? colors;

  const _Item({super.key, required this.size, this.colors});

  @override
  Widget build(BuildContext context) {
    final color = context.palette.primary.base;
    colors?.add(color);
    return ColoredBox(
      color: color,
      child: SizedBox.square(dimension: size),
    );
  }
}

class _ListPage extends StatelessWidget {
  final Object? tag;
  final Widget Function(Widget child) scope;
  final List<Color>? colors;

  const _ListPage({required this.tag, required this.scope, this.colors});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: .start,
        children: [
          GtSharedElement(
            tag: tag,
            child: const _Item(key: _listKey, size: 40),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => scope(
                  Scaffold(
                    body: Align(
                      alignment: .bottomRight,
                      child: GtSharedElement(
                        tag: tag,
                        child: _Item(
                          key: _detailKey,
                          size: 120,
                          colors: colors,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(registerTestAppConfig);

  Future<void> pumpPages(
    WidgetTester tester, {
    Object? tag = _tag,
    bool reduceMotion = false,
    Widget Function(Widget child)? scope,
    List<Color>? colors,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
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
          home: _ListPage(
            tag: tag,
            scope: scope ?? (child) => child,
            colors: colors,
          ),
        ),
      ),
    );
  }

  Finder shuttle() => find.byWidgetPredicate(
    (widget) => '${widget.runtimeType}' == '_GtSharedElementShuttle',
  );

  Future<void> pumpMidway(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('GtSharedElement', () {
    testWidgets('travels and grows between two pages, and back', (
      tester,
    ) async {
      await pumpPages(tester);
      await tester.tap(find.text('Open'));
      await pumpMidway(tester);

      final outward = tester.getRect(shuttle());
      expect(outward.width, inExclusiveRange(40, 120));
      expect(outward.top, greaterThan(0));

      await tester.pumpAndSettle();
      expect(shuttle(), findsNothing);
      expect(tester.getSize(find.byKey(_detailKey)), const Size.square(120));

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await pumpMidway(tester);
      expect(tester.getRect(shuttle()).width, inExclusiveRange(40, 120));

      await tester.pumpAndSettle();
      expect(shuttle(), findsNothing);
      expect(tester.getSize(find.byKey(_listKey)), const Size.square(40));
      expect(tester.takeException(), isNull);
    });

    testWidgets('follows a swipe back, and returns when it is let go', (
      tester,
    ) async {
      await pumpPages(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final swipe = await tester.startGesture(const Offset(5, 300));
      await swipe.moveBy(const Offset(40, 0));
      await swipe.moveBy(const Offset(60, 0));
      await tester.pump();
      await tester.pump();
      expect(shuttle(), findsOneWidget);

      await swipe.moveBy(const Offset(-80, 0));
      await swipe.up();
      await tester.pumpAndSettle();
      expect(find.byKey(_detailKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('keeps the brand of the page it is heading to', (tester) async {
      final colors = <Color>[];
      await pumpPages(
        tester,
        colors: colors,
        scope: (child) => GtThemedScope(theme: kProTheme, child: child),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final brand = tester.element(find.byKey(_detailKey)).palette.primary.base;
      final appBrand = tester
          .element(find.byType(Navigator))
          .palette
          .primary
          .base;
      expect(brand, isNot(appBrand));
      // Built on its page and in the travelling copy.
      expect(colors.length, greaterThan(1));
      expect(colors.toSet(), {brand});
    });

    testWidgets('stays in place when motion is reduced', (tester) async {
      await pumpPages(tester, reduceMotion: true);
      await tester.tap(find.text('Open'));
      await pumpMidway(tester);
      expect(shuttle(), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byKey(_detailKey), findsOneWidget);
    });

    testWidgets('adds nothing without a tag', (tester) async {
      await pumpPages(tester, tag: null);
      expect(find.byType(Hero), findsNothing);
    });

    testWidgets('does not pair with a plain Hero of the same tag', (
      tester,
    ) async {
      await tester.pumpWidget(
        GtThemeProvider(
          theme: kPersonalTheme,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Column(
                children: [
                  const Hero(tag: 'same', child: SizedBox.square(dimension: 9)),
                  const GtSharedElement(
                    tag: 'same',
                    child: SizedBox.square(dimension: 9),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
                    ),
                    child: const SizedBox(
                      height: 50,
                      width: 50,
                      child: Text('Go', textDirection: .ltr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
