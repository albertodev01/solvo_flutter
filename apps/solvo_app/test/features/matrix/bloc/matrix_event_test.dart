// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  const position = (row: 1, column: 0);

  group('MatrixSizeChanged', () {
    test('supports value equality', () {
      expect(MatrixSizeChanged(size: 3), equals(MatrixSizeChanged(size: 3)));
    });

    test('props are correct', () {
      expect(MatrixSizeChanged(size: 3).props, [3]);
    });
  });

  group('MatrixCellEdited', () {
    MatrixCellEdited build() {
      return MatrixCellEdited(position: position, text: '2i');
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [position, '2i']);
    });
  });

  group('MatrixCellSelected', () {
    test('supports value equality', () {
      expect(
        MatrixCellSelected(position: position),
        equals(MatrixCellSelected(position: position)),
      );
    });

    test('props are correct', () {
      expect(MatrixCellSelected(position: position).props, [position]);
      expect(MatrixCellSelected(position: null).props, [null]);
    });
  });

  group('MatrixDecompositionSelected', () {
    MatrixDecompositionSelected build() {
      return MatrixDecompositionSelected(decomposition: Decomposition.qr);
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [Decomposition.qr]);
    });
  });

  group('MatrixSubmitted', () {
    test('supports value equality', () {
      expect(MatrixSubmitted(), equals(MatrixSubmitted()));
    });

    test('props are correct', () {
      expect(MatrixSubmitted().props, <Object?>[]);
    });
  });
}
