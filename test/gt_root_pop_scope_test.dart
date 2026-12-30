import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/test_app_config.dart';

void main() {
  setUpAll(registerTestAppConfig);

  final navigatorKey = GlobalKey<NavigatorState>();

  Future<void> pump(WidgetTester tester, {Widget home = const _Host()}) async {
    await tester.pumpWidget(
      GtThemeProvider(
        theme: kPersonalTheme,
        child: MaterialApp(
          theme: kPersonalTheme.materialLight,
          navigatorKey: navigatorKey,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  _PageState page(WidgetTester tester) {
    return tester.state(find.byType(_Page, skipOffstage: false));
  }

  Future<void> redraw(WidgetTester tester) async {
    tester.state<_HostState>(find.byType(_Host, skipOffstage: false)).redraw();
    await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester) async {
    showModalBottomSheet<void>(
      context: page(tester).context,
      builder: (_) => const SizedBox(height: 200, child: Text('sheet')),
    );
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsOneWidget);
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('a page keeps its state when the dashboard redraws under an '
      'open sheet, and again once the sheet closes', (tester) async {
    await pump(tester);
    final state = page(tester);

    await openSheet(tester);
    await redraw(tester);
    expect(page(tester), same(state));

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await redraw(tester);
    expect(page(tester), same(state));
    expect(state.mounted, isTrue);
  });

  testWidgets('back on the root dashboard asks before closing the app', (
    tester,
  ) async {
    await pump(tester);

    await systemBack(tester);

    expect(find.byType(GtConfirmDialog), findsOneWidget);
    expect(find.byType(_Page), findsOneWidget);
  });

  testWidgets('back still asks after a redraw under a sheet that has since '
      'closed', (tester) async {
    await pump(tester);
    await openSheet(tester);
    await redraw(tester);
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    await systemBack(tester);

    expect(find.byType(GtConfirmDialog), findsOneWidget);
  });

  testWidgets('back with a route above the dashboard pops that route and '
      'does not ask', (tester) async {
    await pump(tester);
    await openSheet(tester);
    await redraw(tester);

    await systemBack(tester);

    expect(find.text('sheet'), findsNothing);
    expect(find.byType(GtConfirmDialog), findsNothing);
    expect(find.byType(_Page), findsOneWidget);
  });

  testWidgets('back on a dashboard opened over another route pops it and '
      'does not ask', (tester) async {
    await pump(tester, home: const Text('below'));
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const _Host()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(_Page), findsOneWidget);

    await systemBack(tester);

    expect(find.byType(_Page), findsNothing);
    expect(find.text('below'), findsOneWidget);
    expect(find.byType(GtConfirmDialog), findsNothing);
  });

  testWidgets('a page that refuses back on a dashboard opened over another '
      'route does not ask to close the app', (tester) async {
    await pump(tester, home: const Text('below'));
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const PopScope(canPop: false, child: _Host()),
      ),
    );
    await tester.pumpAndSettle();

    await systemBack(tester);

    expect(find.byType(_Page), findsOneWidget);
    expect(find.byType(GtConfirmDialog), findsNothing);
  });
}

/// Builds the dashboard afresh on every [_HostState.redraw], as a host app does
/// when an account refresh lands.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  void redraw() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return GtDashboardScaffold(
      onClickHelp: () {},
      data: [GtDashboardPageData(page: _Page())],
    );
  }
}

/// A page whose [State] the tests follow across redraws.
class _Page extends StatefulWidget {
  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
