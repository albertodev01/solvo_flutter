import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';

void main() {
  const color = Color(0xFF112233);

  group('EquationPoint', () {
    test('defaults to a filled point without a label', () {
      const point = EquationPoint(x: 1, y: 2);

      expect(point.label, isNull);
      expect(point.style, GraphPointStyle.filled);
    });

    test('toGraphPoint draws the point in the given color', () {
      const point = EquationPoint(
        x: 1,
        y: 2,
        label: 'root',
        style: GraphPointStyle.outlined,
      );

      expect(
        point.toGraphPoint(color),
        const GraphPoint(
          x: 1,
          y: 2,
          color: color,
          label: 'root',
          style: GraphPointStyle.outlined,
        ),
      );
    });
  });
}
