// The output of this program is what it prints.
// ignore_for_file: avoid_print

import 'dart:io';

/// A program that checks that the tests run every line of an app or a package.
///
/// It reads the `lcov.info` report written by `flutter test --coverage`, lists
/// the lines that no test runs, and exits with code 1 if there is at least one.
/// A report without lines is also an error, because nothing was measured.
///
/// Like the report, it doesn't know about the files that no test imports.
///
/// Run from workspace root, after the tests with coverage:
/// `fvm dart run tools/coverage_check.dart <lcov.info file>`
void main(List<String> arguments) {
  if (arguments.length != 1) {
    print('Usage: dart run tools/coverage_check.dart <lcov.info file>');
    exit(64);
  }

  final report = File(arguments.single);
  if (!report.existsSync()) {
    print(' !! ERROR: "${report.path}" does not exist');
    exit(1);
  }

  final lines = _readLines(report);
  if (lines.isEmpty) {
    print(' !! ERROR: "${report.path}" does not contain any line of code');
    exit(1);
  }

  final missing = lines.where((line) => line.hits == 0).toList();
  if (missing.isEmpty) {
    print(' - All the ${lines.length} lines are covered!');
    return;
  }

  print(
    ' - ERROR: ${missing.length} of ${lines.length} lines are not covered:',
  );
  for (final (:file, :number, hits: _) in missing) {
    print('    - $file:$number');
  }
  exit(1);
}

/// A line of code, and how many times the tests run it.
typedef _Line = ({String file, int number, int hits});

/// Returns every line of code in [report].
///
/// The report has an `SF:<file>` row for each file, followed by a
/// `DA:<line>,<hits>` row for each of its lines. The other rows are totals.
List<_Line> _readLines(File report) {
  final lines = <_Line>[];
  var file = '';

  for (final row in report.readAsLinesSync()) {
    if (row.startsWith('SF:')) {
      file = row.substring('SF:'.length);
    } else if (row.startsWith('DA:')) {
      final values = row.substring('DA:'.length).split(',');
      lines.add(
        (file: file, number: int.parse(values[0]), hits: int.parse(values[1])),
      );
    }
  }

  return lines;
}
