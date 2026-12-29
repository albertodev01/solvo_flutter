// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  const position = (row: 1, column: 0);

  group('SystemEvent', () {
    test('SystemSizeChanged supports value and props equality', () {
      expect(SystemSizeChanged(size: 3), equals(SystemSizeChanged(size: 3)));
      expect(SystemSizeChanged(size: 3).props, [3]);
    });

    test('SystemCellEdited supports value and props equality', () {
      SystemCellEdited build() {
        return SystemCellEdited(position: position, text: '2');
      }

      expect(build(), equals(build()));
      expect(build().props, [position, '2']);
    });

    test('SystemCellSelected supports value and props equality', () {
      SystemCellSelected build() => SystemCellSelected(position: position);

      expect(build(), equals(build()));
      expect(build().props, [position]);
      expect(SystemCellSelected(position: null).props, [null]);
    });

    test('SystemMethodSelected supports value and props equality', () {
      SystemMethodSelected build() {
        return SystemMethodSelected(method: SystemMethod.lu);
      }

      expect(build(), equals(build()));
      expect(build().props, [SystemMethod.lu]);
    });

    test('SystemFieldEdited supports value and props equality', () {
      SystemFieldEdited build() {
        return SystemFieldEdited(field: SystemField.tolerance, text: '1');
      }

      expect(build(), equals(build()));
      expect(build().props, [SystemField.tolerance, '1']);
    });

    test('SystemStartEdited supports value and props equality', () {
      SystemStartEdited build() => SystemStartEdited(index: 1, text: '4');

      expect(build(), equals(build()));
      expect(build().props, [1, '4']);
    });

    test('SystemSubmitted supports value and props equality', () {
      expect(SystemSubmitted(), equals(SystemSubmitted()));
      expect(SystemSubmitted().props, isEmpty);
    });
  });
}
