import 'package:equations/equations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/systems.dart';

void main() {
  ComplexMatrix matrix(List<List<String>> rows) {
    return ComplexMatrix.fromData(
      rows: rows.length,
      columns: rows.length,
      data: rows
          .map((row) => row.map((text) => text.toComplex()!).toList())
          .toList(),
    );
  }

  List<Complex> vector(List<String> texts) {
    return texts.map((text) => text.toComplex()!).toList();
  }

  final lower = matrix(const [
    ['1', '0'],
    ['0.5', '1'],
  ]);
  final upper = matrix(const [
    ['2', '1'],
    ['0', '-1.5'],
  ]);
  final reduced = vector(const ['5', '-1.5']);
  final values = vector(const ['2', '1']);

  group('describeGauss', () {
    test('has the reduced matrix and a line for each unknown', () {
      final work = describeGauss(
        createSystem(),
        upper: upper,
        reduced: reduced,
        values: values,
      );

      expect(work.factors.single.name, 'U | c');
      expect(work.factors.single.isAugmented, isTrue);
      expect(work.factors.single.values, [
        vector(const ['2', '1', '5']),
        vector(const ['0', '-1.5', '-1.5']),
      ]);
      expect(work.lines, ['x₂ = -1.5 / -1.5 = 1', 'x₁ = (5 - x₂) / 2 = 2']);
      expect(work.formula, isNull);
      expect(work.rowOrder, isNull);
    });
  });

  group('describeLu', () {
    DirectWork describe(List<int> order) {
      return describeLu(
        createSystem(),
        lower: lower,
        upper: upper,
        order: order,
        reduced: reduced,
        values: values,
      );
    }

    test('has both factors and the vectors they give', () {
      final work = describe(const [0, 1]);

      expect(work.factors, [lower.toFactor('L'), upper.toFactor('U')]);
      expect(work.formula, 'A = L · U');
      expect(work.rowOrder, isNull);
      expect(work.lines, [
        'L · y = b  →  y = (5, -1.5)',
        'U · x = y  →  x = (2, 1)',
      ]);
    });

    test('has the order of the equations when it changed', () {
      final work = describe(const [1, 0]);

      expect(work.formula, 'P · A = L · U');
      expect(work.rowOrder, '2, 1');
      expect(work.lines.first, 'L · y = P · b  →  y = (5, -1.5)');
    });
  });

  group('describeCholesky', () {
    DirectWork describe(LinearSystem system) {
      return describeCholesky(
        system,
        lower: lower,
        upper: upper,
        reduced: reduced,
        values: values,
      );
    }

    test('names the second factor after the kind of system', () {
      final real = describe(createSystem());
      final complex = describe(
        createSystem(const [
          ['2', 'i', '1'],
          ['-i', '2', '1'],
        ]),
      );

      expect(real.factors, [lower.toFactor('L'), upper.toFactor('Lᵀ')]);
      expect(real.formula, 'A = L · Lᵀ');
      expect(real.lines, [
        'L · y = b  →  y = (5, -1.5)',
        'Lᵀ · x = y  →  x = (2, 1)',
      ]);
      expect(complex.formula, 'A = L · Lᴴ');
      expect(complex.lines.last, 'Lᴴ · x = y  →  x = (2, 1)');
    });

    test('rounds the values, more when the system is complex', () {
      List<String> linesOf(LinearSystem system) {
        return describeCholesky(
          system,
          lower: lower,
          upper: upper,
          reduced: vector(const ['1/3', '1']),
          values: values,
        ).lines;
      }

      expect(linesOf(createSystem()).first, endsWith('(0.3333, 1)'));
      expect(
        linesOf(
          createSystem(const [
            ['2', 'i', '1'],
            ['-i', '2', '1'],
          ]),
        ).first,
        endsWith('(0.333, 1)'),
      );
    });
  });
}
