import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    AppDestination destination,
    Size size,
  ) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: ToolPage(destination: destination, child: const Text('child')),
      ),
    );
  }

  Future<void> pumpSections(
    WidgetTester tester,
    AppDestination destination,
    Size size,
  ) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: ToolPage.sections(
          destination: destination,
          sections: List.generate(
            4,
            (index) => SizedBox(key: Key('$index'), height: 600),
          ),
        ),
      ),
    );
  }

  group('ToolPage', () {
    testWidgets('shows the group and the title above the child', (
      tester,
    ) async {
      await pumpPage(tester, AppDestination.polynomial, desktopSize);

      expect(find.text('SOLVE'), findsOneWidget);
      expect(find.text(tester.l10n.polynomialTitle), findsOneWidget);
      expect(find.text('child'), findsOneWidget);
    });

    testWidgets('shows only the title on phones', (tester) async {
      await pumpPage(tester, AppDestination.integral, phoneSize);

      expect(find.byType(Eyebrow), findsNothing);
      expect(find.text(tester.l10n.integralTitle), findsOneWidget);
    });

    testWidgets('leaves the title of solvers to the shell on phones', (
      tester,
    ) async {
      await pumpPage(tester, AppDestination.polynomial, phoneSize);

      expect(find.text(tester.l10n.polynomialTitle), findsNothing);
      expect(find.text('child'), findsOneWidget);
    });

    testWidgets('gives the child the height left in the window', (
      tester,
    ) async {
      tester.setWindowSize(desktopSize);
      await tester.pumpWidget(
        const TestMaterialApp(
          child: ToolPage(
            destination: AppDestination.plot,
            minFillHeight: 500,
            child: SizedBox.expand(key: Key('child')),
          ),
        ),
      );

      final child = tester.getRect(find.byKey(const Key('child')));
      expect(child.bottom, desktopSize.height - 24);
      expect(
        child.top,
        greaterThan(tester.getRect(find.text(tester.l10n.plotTitle)).bottom),
      );
    });

    testWidgets('scrolls when the window is shorter than minFillHeight', (
      tester,
    ) async {
      tester.setWindowSize(const Size(1440, 300));
      await tester.pumpWidget(
        const TestMaterialApp(
          child: ToolPage(
            destination: AppDestination.plot,
            minFillHeight: 500,
            child: SizedBox.expand(key: Key('child')),
          ),
        ),
      );

      expect(tester.getRect(find.byKey(const Key('child'))).bottom, 500 - 24);
    });

    testWidgets('is in the middle of windows larger than it', (tester) async {
      const size = Size(2400, 1400);
      await pumpPage(tester, AppDestination.plot, size);

      final top = tester.getRect(find.byType(Eyebrow)).top;
      final title = tester.getRect(find.text(tester.l10n.plotTitle));
      final child = tester.getRect(find.text('child'));
      expect(top, greaterThan(100));
      expect(top, moreOrLessEquals(size.height - child.bottom, epsilon: 1));
      expect(title.left, (size.width - LimitedWidth.maxWidth) / 2);
    });

    testWidgets('starts from the top on phones', (tester) async {
      await pumpPage(tester, AppDestination.polynomial, phoneSize);

      expect(tester.getRect(find.text('child')).top, 16);
    });

    testWidgets('has a limited width also when it fills the height', (
      tester,
    ) async {
      const size = Size(2400, 1400);
      tester.setWindowSize(size);
      await tester.pumpWidget(
        const TestMaterialApp(
          child: ToolPage(
            destination: AppDestination.plot,
            minFillHeight: 500,
            child: SizedBox.expand(key: Key('child')),
          ),
        ),
      );

      final child = tester.getRect(find.byKey(const Key('child')));
      expect(child.width, LimitedWidth.maxWidth);
      expect(child.left, size.width - child.right);
      expect(child.bottom, size.height - 24);
    });

    testWidgets('only builds the sections near the screen on phones', (
      tester,
    ) async {
      await pumpSections(tester, AppDestination.polynomial, phoneSize);

      expect(tester.getRect(find.byKey(const Key('0'))).top, 16);
      expect(tester.getRect(find.byKey(const Key('1'))).top, 16 + 600 + 16);
      expect(
        find.byKey(const Key('2'), skipOffstage: false),
        findsNothing,
      );

      await tester.scrollUntilVisible(find.byKey(const Key('3')), 300);
      expect(find.byKey(const Key('3')), findsOneWidget);
    });

    testWidgets('has the title above the sections on phones', (tester) async {
      await pumpSections(tester, AppDestination.integral, phoneSize);

      final title = tester.getRect(find.text(tester.l10n.integralTitle));
      final first = tester.getRect(find.byKey(const Key('0')));
      expect(title.top, 16);
      expect(first.top, title.bottom + 16);
    });

    testWidgets('builds every section in larger windows', (tester) async {
      await pumpSections(tester, AppDestination.matrix, desktopSize);

      final first = tester.getRect(find.byKey(const Key('0')));
      final second = tester.getRect(find.byKey(const Key('1')));
      expect(second.top, first.bottom + 16);
      expect(find.byKey(const Key('3')), findsOneWidget);
    });
  });
}
