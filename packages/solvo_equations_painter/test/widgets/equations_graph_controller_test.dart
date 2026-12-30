import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/widgets/widgets.dart';

void main() {
  late EquationsGraphController controller;

  setUp(() {
    controller = EquationsGraphController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('EquationsGraphController', () {
    test('starts at the default viewport', () {
      expect(controller.value, const GraphViewport());
      expect(controller.initialViewport, const GraphViewport());
    });

    test('starts at the given viewport', () {
      const viewport = GraphViewport(center: Offset(1, 2), range: 3);
      final custom = EquationsGraphController(initialViewport: viewport);
      addTearDown(custom.dispose);

      expect(custom.value, viewport);
    });

    test('zoomIn and zoomOut zoom by zoomStep and notify', () {
      var notifications = 0;
      controller
        ..addListener(() => notifications++)
        ..zoomIn();

      expect(controller.value.range, 10 / EquationsGraphController.zoomStep);

      controller
        ..zoomOut()
        ..zoomOut();

      expect(
        controller.value.range,
        closeTo(10 * EquationsGraphController.zoomStep, 1e-9),
      );
      expect(notifications, 3);
    });

    test('reset returns to the initial viewport', () {
      controller
        ..value = const GraphViewport(center: Offset(5, 5))
        ..reset();

      expect(controller.value, const GraphViewport());
    });

    test('reset follows a changed initial viewport', () {
      controller
        ..initialViewport = const GraphViewport(range: 4)
        ..reset();

      expect(controller.value, const GraphViewport(range: 4));
    });
  });
}
