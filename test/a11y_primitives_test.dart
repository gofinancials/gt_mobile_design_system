import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/semantics_matchers.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return GtThemeProvider(
      theme: kPersonalTheme,
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    );
  }

  /// Every label in the tree under the scaffold, in reading order.
  List<String> labelsOf(WidgetTester tester) {
    final labels = <String>[];
    void visit(SemanticsNode node) {
      final label = node.getSemanticsData().label;
      if (label.isNotEmpty) labels.add(label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(Scaffold)));
    return labels;
  }

  group('a labelled button', () {
    final buttons = <String, Widget Function({bool isDisabled})>{
      'GtRaisedButton': ({bool isDisabled = false}) => GtRaisedButton(
        onPressed: () {},
        text: 'Pay',
        semanticLabel: 'Pay now',
        isDisabled: isDisabled,
      ),
      'GtTextButton': ({bool isDisabled = false}) => GtTextButton(
        onPressed: () {},
        text: 'Pay',
        semanticLabel: 'Pay now',
        isDisabled: isDisabled,
      ),
      'GtOutlineButton': ({bool isDisabled = false}) => GtOutlineButton(
        onPressed: () {},
        text: 'Pay',
        semanticLabel: 'Pay now',
        isDisabled: isDisabled,
      ),
      'GtIconButton': ({bool isDisabled = false}) => GtIconButton(
        icon: GtIcons.spark,
        onPressed: () {},
        semanticLabel: 'Pay now',
        isDisabled: isDisabled,
      ),
    };

    for (final MapEntry(key: name, value: build) in buttons.entries) {
      testWidgets('$name keeps its tap action under the label', (tester) async {
        await withSemantics(tester, () async {
          await tester.pumpWidget(buildTestWidget(build()));

          expect(labelsOf(tester), ['Pay now']);
          expectSemantics(
            tester,
            find.bySemanticsLabel('Pay now'),
            label: 'Pay now',
            isButton: true,
            isEnabled: true,
            hasTapAction: true,
          );
        });
      });

      testWidgets('$name announces as disabled under the label', (
        tester,
      ) async {
        await withSemantics(tester, () async {
          await tester.pumpWidget(buildTestWidget(build(isDisabled: true)));

          expectSemantics(
            tester,
            find.bySemanticsLabel('Pay now'),
            isButton: true,
            isEnabled: false,
            hasTapAction: false,
          );
        });
      });
    }

    testWidgets('a loading button keeps its name', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            GtRaisedButton(onPressed: () {}, text: 'Pay', isLoading: true),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.bySemanticsLabel('Pay, Loading'), findsOneWidget);
      });
    });

    testWidgets('an explicit loading label wins', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            GtRaisedButton(
              onPressed: () {},
              text: 'Pay',
              isLoading: true,
              loadingSemanticLabel: 'Paying',
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));

        expect(find.bySemanticsLabel('Paying'), findsOneWidget);
      });
    });
  });

  group('GtInkWell', () {
    testWidgets('keeps the tap action when its children are excluded', (
      tester,
    ) async {
      var taps = 0;
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            GtCheckBox<String>(
              value: 'terms',
              isActive: false,
              semanticsLabel: 'Accept terms',
              onChanged: (_) => taps++,
            ),
          ),
        );

        expectSemantics(
          tester,
          find.byType(GtCheckBox<String>),
          label: 'Accept terms',
          isChecked: false,
          hasTapAction: true,
        );

        final node = semanticsNodeOf(tester, find.byType(GtCheckBox<String>));
        semanticsOwnerOf(tester).performAction(node.id, SemanticsAction.tap);
        await tester.pump();
        expect(taps, 1);
      });
    });

    testWidgets('a surface with no callbacks is not a button', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(const GtListTile(text: 'Static row')),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Static row'),
          isButton: false,
          hasTapAction: false,
        );
      });
    });

    testWidgets('a surface with a callback stays a button', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(GtListTile(text: 'Open row', onTap: () {})),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Open row'),
          isButton: true,
          hasTapAction: true,
        );
      });
    });
  });

  group('GtTextField', () {
    testWidgets('names the field by its label, with no extra node', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            const GtTextField(label: 'Email', hintText: 'you@example.com'),
          ),
        );

        expect(labelsOf(tester), [contains('Email')]);
        expect(labelsOf(tester).join(), isNot(contains('Input Field')));
        expectSemantics(
          tester,
          find.byType(TextField),
          label: allOf(contains('Email'), contains('you@example.com')),
          isTextField: true,
        );
      });
    });

    testWidgets('reads a label that is also the hint once', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(const GtTextField(label: 'Email')),
        );

        expectSemantics(
          tester,
          find.byType(TextField),
          label: 'Email',
          isTextField: true,
        );
      });
    });

    testWidgets('a semantics label names the field itself', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            const GtTextField(hintText: '0.00', semanticsLabel: 'Amount'),
          ),
        );

        expectSemantics(
          tester,
          find.byType(TextField),
          label: allOf(startsWith('Amount'), contains('0.00')),
          isTextField: true,
        );
      });
    });

    testWidgets('keeps a suffix control reachable on its own', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            GtTextField(
              label: 'Code',
              suffix: GtIconButton(
                icon: GtIcons.cancel,
                onPressed: () {},
                semanticLabel: 'Clear',
              ),
            ),
          ),
        );

        expectSemantics(
          tester,
          find.bySemanticsLabel('Clear'),
          label: 'Clear',
          isButton: true,
          hasTapAction: true,
        );
      });
    });
  });

  group('GtTapTarget semantics', () {
    testWidgets('reports the expanded area as the control size', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            GtCheckBox<String>(
              value: 'terms',
              isActive: false,
              semanticsLabel: 'Accept terms',
              onChanged: (_) {},
            ),
          ),
        );

        final rect = semanticsNodeOf(
          tester,
          find.bySemanticsLabel('Accept terms'),
        ).rect;
        expect(rect.width, greaterThanOrEqualTo(44));
        expect(rect.height, greaterThanOrEqualTo(44));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      });
    });

    testWidgets('the app bar buttons are reachable and meet the 44 minimum', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          GtThemeProvider(
            theme: kPersonalTheme,
            child: MaterialApp(navigatorKey: navigator, home: const SizedBox()),
          ),
        );
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              appBar: GtAppBar(title: 'DOCUMENTS', trailing: GtCancelButton()),
              body: SizedBox(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Both buttons must be in the tree, or the guidelines below would
        // pass with nothing to measure.
        for (final label in ['Back', 'Close']) {
          final node = find.semantics.byLabel(label);
          expect(node, findsOneWidget, reason: '"$label" is in the tree');
          expect(
            node.evaluate().single.getSemanticsData().flagsCollection.isButton,
            isTrue,
          );
        }
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        // Not androidTapTargetGuideline: GtTapTarget's minimum is 44, by
        // choice, short of Android's 48.
      });
    });

    testWidgets('stays reachable in a table cell smaller than its area', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          buildTestWidget(
            Table(
              defaultVerticalAlignment: .middle,
              columnWidths: const {
                0: FixedColumnWidth(32),
                1: FlexColumnWidth(),
                2: FixedColumnWidth(32),
              },
              children: const [
                TableRow(
                  children: [
                    GtBackButton(routeStackSensitive: false),
                    GtText('Title'),
                    GtCancelButton(),
                  ],
                ),
              ],
            ),
          ),
        );

        for (final label in ['Back', 'Close']) {
          final node = find.semantics.byLabel(label);
          expect(node, findsOneWidget, reason: '"$label" is in the tree');
          expect(
            node.evaluate().single.getSemanticsData().flagsCollection.isButton,
            isTrue,
          );
        }
        final back = find.semantics.byLabel('Back').evaluate().single;
        expect(back.rect.width, greaterThanOrEqualTo(44));
        expect(back.rect.height, greaterThanOrEqualTo(44));
      });
    });

    testWidgets('modal app bars keep their back and close buttons', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        final navigator = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          GtThemeProvider(
            theme: kPersonalTheme,
            child: MaterialApp(navigatorKey: navigator, home: const SizedBox()),
          ),
        );
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: Column(
                children: [
                  GtModalAppBar(title: 'Filter'),
                  GtModalAppBar.extended(
                    title: 'Statement',
                    action: GtCancelButton(),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.semantics.byLabel('Close'), findsNWidgets(2));
        expect(find.semantics.byLabel('Back'), findsOneWidget);
      });
    });
  });
}
