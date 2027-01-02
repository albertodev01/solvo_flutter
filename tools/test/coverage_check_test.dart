import 'package:test/test.dart';

import 'utils/sandbox.dart';

void main() {
  late Sandbox sandbox;

  setUp(() => sandbox = Sandbox());
  tearDown(() => sandbox.delete());

  Future<ToolResult> check(String report) {
    sandbox.write('lcov.info', report);
    return sandbox.run('coverage_check', ['lcov.info']);
  }

  group('coverage_check', () {
    test('passes when every line is covered', () async {
      final (:exitCode, :output) = await check(
        'SF:lib/a.dart\nDA:3,1\nDA:5,12\nLF:2\nLH:2\nend_of_record\n'
        'SF:lib/b.dart\nDA:9,4\nLF:1\nLH:1\nend_of_record\n',
      );

      expect(exitCode, 0);
      expect(output, contains('All the 3 lines are covered'));
    });

    test('lists the lines that are not covered, with their file', () async {
      final (:exitCode, :output) = await check(
        'SF:lib/a.dart\nDA:3,1\nDA:5,0\nLF:2\nLH:1\nend_of_record\n'
        'SF:lib/b.dart\nDA:9,0\nDA:10,2\nLF:2\nLH:1\nend_of_record\n',
      );

      expect(exitCode, 1);
      expect(output, contains('2 of 4 lines are not covered'));
      expect(output, contains('- lib/a.dart:5\n'));
      expect(output, contains('- lib/b.dart:9\n'));
      expect(output, isNot(contains('lib/a.dart:3')));
      expect(output, isNot(contains('lib/b.dart:10')));
    });

    test('fails when nothing was measured', () async {
      for (final report in ['', 'SF:lib/a.dart\nLF:0\nLH:0\nend_of_record\n']) {
        final (:exitCode, :output) = await check(report);

        expect(exitCode, 1);
        expect(output, contains('does not contain any line of code'));
      }
    });

    test('fails when the report is corrupted', () async {
      for (final row in ['DA:3', 'DA:3,x', 'DA:']) {
        final (:exitCode, output: _) = await check('SF:lib/a.dart\n$row\n');

        expect(exitCode, isNot(0), reason: row);
      }
    });

    test('fails when there is no report', () async {
      final (:exitCode, :output) = await sandbox.run('coverage_check', [
        'lcov.info',
      ]);

      expect(exitCode, 1);
      expect(output, contains('"lcov.info" does not exist'));
    });

    test('explains how to use it without exactly one file', () async {
      for (final arguments in [
        <String>[],
        ['a.info', 'b.info'],
      ]) {
        final (:exitCode, :output) = await sandbox.run(
          'coverage_check',
          arguments,
        );

        expect(exitCode, 64);
        expect(output, contains('Usage:'));
      }
    });
  });
}
