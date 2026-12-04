import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_mobile_ui/gt_mobile_ui.dart';

import 'helpers/semantics_matchers.dart';
import 'helpers/test_app_config.dart';

void main() {
  setUpAll(registerTestAppConfig);

  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      GtThemeProvider(
        theme: kPersonalTheme,
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  /// Every node whose own label is [label].
  SemanticsFinder labelled(String label) {
    return find.semantics.byPredicate(
      (node) => node.getSemanticsData().label == label,
    );
  }

  /// The heading level of the one node labelled [label].
  int headingLevelOf(String label) {
    final nodes = labelled(label).evaluate();
    expect(nodes, hasLength(1), reason: 'one node reads "$label"');
    return nodes.single.getSemanticsData().headingLevel;
  }

  group('headings', () {
    testWidgets('a page header title is a level 1 heading', (tester) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const GtPageHeader(title: 'Send money', subtitle: 'To anyone'),
        );

        expect(headingLevelOf('Send money'), 1);
      });
    });

    testWidgets('a section header reads in its own case at level 2', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pump(tester, const GtSectionHeader('Recent transfers'));

        expect(find.text('RECENT TRANSFERS'), findsOneWidget);
        expect(headingLevelOf('Recent transfers'), 2);
      });
    });

    testWidgets('rich text wholly in a heading tag is a heading', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pump(
          tester,
          const Column(
            children: [
              GtRichText('<h3>Your savings</h3>'),
              GtRichText('Plain <b>bold</b> copy'),
            ],
          ),
        );

        expect(headingLevelOf('Your savings'), 3);
        final plain = find.semantics.byPredicate(
          (node) => node.getSemanticsData().label.contains('Plain'),
        );
        expect(plain.evaluate().single.getSemanticsData().headingLevel, 0);
      });
    });
  });

  testWidgets('a two-column row reads as one label and value', (tester) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        const GtDoubleColumnListTile('Account name', value: 'Ada Obi'),
      );

      final rows = labelled('Account name').evaluate();
      expect(rows, hasLength(1));
      expect(rows.single.getSemanticsData().value, 'Ada Obi');
      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().label == 'Ada Obi',
        ),
        findsNothing,
      );
    });
  });

  testWidgets('an interactive suffix keeps its own stop in a row', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        GtDoubleColumnListTile(
          'Reference',
          value: 'GT-1234',
          valueSuffix: GtIconButton(
            icon: GtIcons.copy,
            semanticLabel: 'Copy reference',
            onPressed: () {},
          ),
        ),
      );

      expect(labelled('Reference'), findsOneWidget);
      expectSemantics(
        tester,
        find.bySemanticsLabel('Copy reference'),
        isButton: true,
      );
    });
  });

  testWidgets('a masked amount is read as hidden, not as stars', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        const GtTransactionListTile(
          'Ada Obi',
          subtitle: 'Transfer',
          amount: 25000,
          isDebit: true,
          maskAmount: true,
        ),
      );

      final tile = find.semantics.byPredicate(
        (node) => node.getSemanticsData().label.contains('Ada Obi'),
      );
      final label = tile.evaluate().first.getSemanticsData().label;
      expect(label, contains('Amount hidden'));
      expect(label, isNot(contains('*')));
    });
  });

  testWidgets('a pin input names its length by default', (tester) async {
    await withSemantics(tester, () async {
      await pump(tester, const GtPinInput(length: 4, autoFocus: false));

      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().label.contains('4-digit code'),
        ),
        findsWidgets,
      );
    });
  });

  testWidgets('a row reads after the heading above it', (tester) async {
    await withSemantics(tester, () async {
      await pump(
        tester,
        const Column(
          children: [
            GtSectionHeader('Details'),
            GtDoubleColumnListTile('Amount', value: '₦500'),
          ],
        ),
      );

      final order = <String>[];
      void visit(SemanticsNode node) {
        final label = node.getSemanticsData().label;
        if (label.isNotEmpty) order.add(label);
        for (final child in node.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        )) {
          visit(child);
        }
      }

      visit(semanticsOwnerOf(tester).rootSemanticsNode!);
      expect(order.indexOf('Details'), lessThan(order.indexOf('Amount')));
    });
  });
}
