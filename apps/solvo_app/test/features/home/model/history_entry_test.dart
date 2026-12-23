import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';

void main() {
  group('HistoryEntry', () {
    HistoryEntry createEntry({String result = '−1, 1'}) {
      return (
        tool: AppDestination.polynomial,
        input: 'x^2 - 1 = 0',
        result: result,
      );
    }

    test('supports value equality', () {
      expect(createEntry(), equals(createEntry()));
      expect(createEntry(), isNot(createEntry(result: '1')));
    });
  });
}
