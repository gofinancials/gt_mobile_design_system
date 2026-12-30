import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/semantics_matchers.dart';

const _recipient = GtReceiptParticipant(
  title: 'Frances Nkatie',
  image: AppImageData(GtVectors.logo),
);

void main() {
  /// Pumps [child] on a screen pushed over a first route, so back buttons
  /// that only show when they can pop are drawn.
  Future<void> pumpPushed(
    WidgetTester tester,
    Widget child, {
    double width = 430,
  }) async {
    tester.view.physicalSize = Size(width, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      GtThemeProvider(
        theme: kPersonalTheme,
        child: MaterialApp(navigatorKey: navigator, home: const SizedBox()),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => child),
    );
    await tester.pumpAndSettle();
  }

  Widget screen(Widget body, {PreferredSizeWidget? appBar}) {
    return Scaffold(
      appBar: appBar,
      body: Center(
        child: Padding(padding: const EdgeInsets.all(16), child: body),
      ),
    );
  }

  group('GtBackButton and GtCancelButton', () {
    testWidgets('announce Back and Close by default', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            const Row(
              mainAxisAlignment: .spaceBetween,
              children: [GtBackButton(), GtCancelButton()],
            ),
          ),
        );

        expect(find.bySemanticsLabel('Back'), findsOneWidget);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        expectSemantics(
          tester,
          find.bySemanticsLabel('Back'),
          isButton: true,
          hasTapAction: true,
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    testWidgets('take an override', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            const Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                GtBackButton(semanticsLabel: 'Back to accounts'),
                GtCancelButton(semanticsLabel: 'Close receipt'),
              ],
            ),
          ),
        );

        expect(find.bySemanticsLabel('Back to accounts'), findsOneWidget);
        expect(find.bySemanticsLabel('Close receipt'), findsOneWidget);
      });
    });

    testWidgets('label the app bar back button on every poppable screen', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(const SizedBox(), appBar: const GtAppBar(title: 'DOCUMENTS')),
        );

        expect(find.bySemanticsLabel('Back'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });
  });

  group('app bars', () {
    testWidgets('GtHomeAppBar names every button by default', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            const SizedBox(),
            appBar: GtHomeAppBar(
              userFullName: 'Alex Lobaloba',
              onClickAvatar: () {},
              onClickHelp: () {},
              onClickSearch: () {},
              onClickHide: () {},
              onClickNotification: () {},
              onToggleAccounts: () {},
              toggleAccountText: 'All Accounts',
            ),
          ),
          // The test font is far wider than the app's, so the full bar needs
          // more room here than on a phone.
          width: 600,
        );

        for (final label in [
          'Profile',
          'Help',
          'Search',
          'Hide balance',
          'Notifications',
        ]) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    testWidgets('GtHomeAppBar names the hide button by what it will do', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            const SizedBox(),
            appBar: GtHomeAppBar(onClickHide: () {}, isBalanceHidden: true),
          ),
        );

        expect(find.bySemanticsLabel('Show balance'), findsOneWidget);
      });
    });

    testWidgets('GtProAppBar names every button by default', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            const SizedBox(),
            appBar: GtProAppBar(
              fullName: 'Alex Lobaloba',
              businessName: 'Lobaloba Foods',
              verified: true,
              onClickStat: () {},
              onClickProfile: () {},
              onClickNotification: () {},
            ),
          ),
        );

        for (final label in ['Profile', 'Statistics', 'Notifications']) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        expect(find.bySemanticsLabel(RegExp('Verified')), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });
  });

  group('icon-only controls', () {
    testWidgets('GtAdvertCard names its dismiss icon', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            GtAdvertCard(
              color: Colors.indigo,
              illustration: const AppImageData(GtVectors.logo),
              title: 'Save more',
              subtitle: 'Open a Stash today.',
              actionLabel: 'Start',
              onPressed: () {},
              onDismiss: () {},
            ),
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Close'),
          isButton: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtKeyPadGrid names its delete and biometric keys', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            GtKeyPadGrid(controller: controller, limit: 4, onBioAuth: () {}),
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Delete'),
          isButton: true,
          hasTapAction: true,
        );
        expectSemantics(
          tester,
          find.bySemanticsLabel('Use biometrics'),
          isButton: true,
          hasTapAction: true,
        );
        expectSemantics(
          tester,
          find.bySemanticsLabel('7'),
          isButton: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtSearchField names its clear button', (tester) async {
      final controller = GtInputController(text: 'rent');
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(GtSearchField(controller: controller, hintText: 'Search')),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Clear text'),
          isButton: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('a read-only GtSearchField is a named button', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(tester, screen(GtSearchField.forAction(onTap: () {})));

        expectSemantics(
          tester,
          find.bySemanticsLabel('Search'),
          isButton: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtPasswordField names its visibility toggle', (tester) async {
      final controller = GtInputController();
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(GtPasswordField(label: 'Password', controller: controller)),
        );

        expect(find.bySemanticsLabel('Show password'), findsOneWidget);
      });
    });

    testWidgets('GtMoreContextMenu is a named disclosure', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          screen(
            GtMoreContextMenu<void>(
              items: [
                GtContextMenuItem(
                  label: 'Rename',
                  icon: GtIcons.spark,
                  onTap: () {},
                ),
              ],
            ),
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Show menu'),
          isButton: true,
          hasTapAction: true,
        );
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    testWidgets('GtReceiptScaffold names its download button', (tester) async {
      await withSemantics(tester, () async {
        await pumpPushed(
          tester,
          GtReceiptScaffold(
            body: const GtReceiptBody(
              amount: '20,000.00',
              status: GtReceiptStatusData(status: GtReceiptStatus.success),
              from: _recipient,
              to: _recipient,
              details: GtReceiptDetails(
                tiles: [GtReceiptTileData(label: 'Reference', value: 'TRX24')],
              ),
            ),
            onClose: () {},
            onDownload: () {},
          ),
        );

        expect(find.bySemanticsLabel('Download'), findsOneWidget);
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });
  });
}
