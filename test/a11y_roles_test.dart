import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_foundation/foundation.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/semantics_matchers.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Widget? bottomNavigationBar,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GtThemeProvider(
        theme: kPersonalTheme,
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: bottomNavigationBar,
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

  /// Every label under the scaffold, in the order a screen reader moves
  /// through them, sort keys included.
  List<String> labelsOf(WidgetTester tester) {
    final labels = <String>[];
    void visit(SemanticsNode node) {
      final label = node.getSemanticsData().label;
      if (label.isNotEmpty) labels.add(label);
      node
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
          .forEach(visit);
    }

    visit(tester.getSemantics(find.byType(Scaffold)));
    return labels;
  }

  /// The labels of tappable buttons that hold another tappable button.
  List<String> nestedButtonsOf(WidgetTester tester) {
    bool isTappableButton(SemanticsNode node) {
      final data = node.getSemanticsData();
      return data.flagsCollection.isButton &&
          data.hasAction(SemanticsAction.tap);
    }

    bool holdsButton(SemanticsNode node) {
      var found = false;
      node.visitChildren((child) {
        if (isTappableButton(child) || holdsButton(child)) found = true;
        return !found;
      });
      return found;
    }

    final nested = <String>[];
    void visit(SemanticsNode node) {
      if (isTappableButton(node) && holdsButton(node)) {
        nested.add(node.getSemanticsData().label);
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(Scaffold)));
    return nested;
  }

  group('tabs', () {
    testWidgets('GtTabPill says it is a selected tab and where it sits', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          Row(
            children: [
              for (final (index, text) in ['Overview', 'History'].indexed)
                GtTabPill<int>(
                  text: text,
                  value: index,
                  activeValue: 0,
                  onSelect: (_) {},
                  tabIndex: index,
                  tabCount: 2,
                ),
            ],
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Overview\nTab 1 of 2'),
          isSelected: true,
          hasTapAction: true,
        );
        expectSemantics(
          tester,
          find.bySemanticsLabel('History\nTab 2 of 2'),
          isSelected: false,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtBottomNavigationBar gives each tab its position', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const SizedBox(),
          bottomNavigationBar: GtBottomNavigationBar(
            style: .android,
            currentIndex: 0,
            onIndexChanged: (_) {},
            items: const [
              GtBottomNavigationItem(
                selectedIcon: Icons.home,
                unselectedIcon: Icons.home_outlined,
                label: 'Home',
              ),
              GtBottomNavigationItem(
                selectedIcon: Icons.wallet,
                unselectedIcon: Icons.wallet_outlined,
                label: 'Payments',
              ),
            ],
          ),
        );

        expect(find.bySemanticsLabel('Home\nTab 1 of 2'), findsOneWidget);
        expect(find.bySemanticsLabel('Payments\nTab 2 of 2'), findsOneWidget);
      });
    });
  });

  group('choice tiles are one stop with their state', () {
    testWidgets('GtRadioTile', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtRadioTile<int>(
            'Monthly',
            value: 1,
            groupValue: 1,
            onChanged: (_) {},
          ),
        );

        expect(labelsOf(tester), ['Monthly']);
        expectSemantics(
          tester,
          find.bySemanticsLabel('Monthly'),
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtCheckBoxTile', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtCheckBoxTile<String>(
            'Accept terms',
            subtitle: 'Read them first',
            value: 'terms',
            isActive: true,
            onChanged: (_) {},
          ),
        );

        expect(labelsOf(tester), [
          allOf(contains('Accept terms'), contains('Read them first')),
        ]);
        expectSemantics(
          tester,
          find.bySemanticsLabel(RegExp('Accept terms')),
          isChecked: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtSwitchTile', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtSwitchTile('Notifications', value: true, onChanged: (_) {}),
        );

        expect(labelsOf(tester), ['Notifications']);
        expectSemantics(
          tester,
          find.bySemanticsLabel('Notifications'),
          isToggled: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtSelectableCard is a radio', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtSelectableCard<int>(
            selected: true,
            value: 1,
            onSelect: (_) {},
            semanticsLabel: 'Savings',
            child: const GtText('Savings'),
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Savings'),
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtMenuListTile reads its label once', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtMenuListTile<int>(
            'Rename',
            icon: GtIcons.spark,
            value: 1,
            onSelect: (_) {},
          ),
        );

        expect(labelsOf(tester), ['Rename']);
      });
    });
  });

  testWidgets('GtDateField is a named button that reads its value', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        GtDateField(
          label: 'Date of birth',
          controller: GtCalendarController(
            GtCalendarValue(day: DateTime(2026, 3, 1)),
          ),
        ),
      );

      expectSemantics(
        tester,
        find.bySemanticsLabel(RegExp('^Date of birth')),
        label: allOf(startsWith('Date of birth, '), contains('2026')),
        isButton: true,
        hasTapAction: true,
      );
    });
  });

  testWidgets('GtStatusTracker steps announce their state', (tester) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        const GtStatusTracker(
          steps: [
            GtStatusStepData(label: 'Sent', state: .success, subtitle: '10:00'),
            GtStatusStepData(label: 'Processing', state: .active),
            GtStatusStepData(
              label: 'Delivered',
              state: .pending,
              stateSemanticsLabel: 'Waiting',
            ),
          ],
        ),
        settle: false,
      );

      expectSemantics(
        tester,
        find.bySemanticsLabel(RegExp('^Sent')),
        value: 'Completed',
      );
      expectSemantics(
        tester,
        find.bySemanticsLabel(RegExp('^Processing')),
        value: 'In progress',
      );
      expectSemantics(
        tester,
        find.bySemanticsLabel(RegExp('^Delivered')),
        value: 'Waiting',
      );
    });
  });

  group('no button inside a button', () {
    testWidgets('GtAlertBanner keeps its close button apart', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          GtAlertBanner(
            title: 'Verify your email',
            subtitle: 'Tap to resend the link',
            icon: const GtIcon(GtIcons.spark),
            onClose: () {},
            onTap: () {},
          ),
        );

        expect(nestedButtonsOf(tester), isEmpty);
        expectSemantics(
          tester,
          find.bySemanticsLabel(RegExp('Verify your email')),
          label: allOf(
            contains('Verify your email'),
            contains('Tap to resend the link'),
          ),
          isButton: true,
          hasTapAction: true,
        );
        expectSemantics(
          tester,
          find.bySemanticsLabel('Close'),
          isButton: true,
          hasTapAction: true,
        );
        // The message is read before the close button drawn above it.
        expect(labelsOf(tester), [contains('Verify your email'), 'Close']);
      });
    });

    testWidgets('GtLessonCard has one button', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          SizedBox(
            height: 360,
            child: GtLessonCard(
              title: 'Budgeting',
              description: 'Plan where your money goes',
              totalLessons: 4,
              duration: const Duration(minutes: 12),
              illustration: const AppImageData(GtVectors.logo),
              onTap: () {},
            ),
          ),
        );

        expect(nestedButtonsOf(tester), isEmpty);
        expectSemantics(
          tester,
          find.bySemanticsLabel(RegExp('Budgeting', caseSensitive: false)),
          isButton: true,
          hasTapAction: true,
        );
      });
    });
  });

  group('copy controls say they copy', () {
    testWidgets('GtCopyTile', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const GtCopyTile(
            'Account number',
            value: '0123456789',
            leading: GtIcons.spark,
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel(RegExp('Account number')),
          hint: 'Copy',
          isButton: true,
        );
      });
    });

    testWidgets('GtAccountCopyPill reads its number once', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const GtAccountCopyPill('0123456789', variant: .personal),
        );

        expect(labelsOf(tester), ['0123456789']);
        expectSemantics(
          tester,
          find.bySemanticsLabel('0123456789'),
          hint: 'Copy',
          isButton: true,
          hasTapAction: true,
        );
      });
    });

    testWidgets('GtCopyPill names its default label in its own case', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pump(tester, const GtCopyPill('0123456789'));

        expect(labelsOf(tester), ['Copy']);
      });
    });
  });
}
