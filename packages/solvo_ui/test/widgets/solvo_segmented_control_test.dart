// For equality tests
// ignore_for_file: prefer_const_constructors

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';
import 'package:solvo_ui/src/widgets/solvo_segmented_control.dart';

void main() {
  const colors = SolvoColors.light();
  const segments = [
    SolvoSegment(value: 1, label: 'Simpson'),
    SolvoSegment(value: 2, label: 'Midpoint'),
  ];

  Future<void> pumpControl(
    WidgetTester tester,
    Widget child, {
    SolvoTheme theme = const SolvoTheme(),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme.toThemeData(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  Color? labelColor(WidgetTester tester, String label) {
    return tester.widget<Text>(find.text(label)).style?.color;
  }

  group('SolvoSegment', () {
    test('supports value equality', () {
      SolvoSegment<int> build() => SolvoSegment(
        value: 1,
        label: 'Simpson',
      );

      expect(build(), build());
      expect(build().props, [1, 'Simpson']);
      expect(build(), isNot(segments.last));
    });
  });

  group('SolvoSegmentedControl', () {
    testWidgets('reports the value of the tapped segment', (tester) async {
      final changes = <int>[];
      await pumpControl(
        tester,
        SolvoSegmentedControl(
          segments: segments,
          selected: 1,
          onChanged: changes.add,
        ),
      );

      await tester.tap(find.text('Midpoint'));

      expect(changes, [2]);
    });

    testWidgets('ignores taps on the selected segment', (tester) async {
      final changes = <int>[];
      await pumpControl(
        tester,
        SolvoSegmentedControl(
          segments: segments,
          selected: 1,
          onChanged: changes.add,
        ),
      );

      await tester.tap(find.text('Simpson'));

      expect(changes, isEmpty);
    });

    testWidgets('highlights only the selected segment', (tester) async {
      await pumpControl(
        tester,
        SolvoSegmentedControl(
          segments: segments,
          selected: 1,
          onChanged: (_) {},
        ),
      );

      expect(labelColor(tester, 'Simpson'), colors.textHeading);
      expect(labelColor(tester, 'Midpoint'), colors.textPrimary);
    });

    testWidgets('fades out and ignores taps when onChanged is null', (
      tester,
    ) async {
      await pumpControl(
        tester,
        const SolvoSegmentedControl(
          segments: segments,
          selected: 1,
          onChanged: null,
        ),
      );

      await tester.tap(find.text('Midpoint'));

      final finder = find.descendant(
        of: find.byType(SolvoSegmentedControl<int>),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(finder).opacity, 0.5);
    });

    testWidgets('scrolls when the labels are wider than the space', (
      tester,
    ) async {
      final changes = <int>[];
      await pumpControl(
        tester,
        SizedBox(
          width: 120,
          child: SolvoSegmentedControl(
            segments: segments,
            selected: 1,
            onChanged: changes.add,
          ),
        ),
      );

      await tester.ensureVisible(find.text('Midpoint'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Midpoint'));

      expect(changes, [2]);
    });

    testWidgets('gives every segment the same width when expanded', (
      tester,
    ) async {
      await pumpControl(
        tester,
        SizedBox(
          width: 400,
          child: SolvoSegmentedControl(
            segments: segments,
            selected: 1,
            expanded: true,
            onChanged: (_) {},
          ),
        ),
      );
      final widths = find
          .byType(InkWell)
          .evaluate()
          .map((element) => element.size?.width)
          .toSet();

      expect(widths, {194.0});
    });

    testWidgets('changes with the keyboard', (tester) async {
      final changes = <int>[];
      await pumpControl(
        tester,
        SolvoSegmentedControl(
          segments: segments,
          selected: 1,
          onChanged: changes.add,
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(changes, [2]);
    });

    testWidgets('describes the group and its choices to screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpControl(
        tester,
        SolvoSegmentedControl(
          segments: segments,
          selected: 1,
          semanticsLabel: 'Rule',
          onChanged: (_) {},
        ),
      );

      expect(find.bySemanticsLabel('Rule'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Simpson')),
        isSemantics(
          label: 'Simpson',
          isButton: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Midpoint')),
        isSemantics(label: 'Midpoint', isSelected: false),
      );

      handle.dispose();
    });

    testWidgets('tints its shadow with the shadow role', (tester) async {
      for (final theme in const [SolvoTheme(), SolvoTheme.dark()]) {
        await pumpControl(
          tester,
          SolvoSegmentedControl(
            segments: segments,
            selected: 1,
            onChanged: (_) {},
          ),
          theme: theme,
        );
        await tester.pumpAndSettle();

        final shadows = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(SolvoSegmentedControl<int>),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .expand((decoration) => decoration.boxShadow ?? <BoxShadow>[]);

        expect(
          shadows.single.color,
          theme.colors.shadow.withValues(alpha: 0.12),
        );
      }
    });
  });
}
