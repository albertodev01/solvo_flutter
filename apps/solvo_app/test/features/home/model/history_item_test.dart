import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/history.dart';

void main() {
  group('HistoryItem', () {
    HistoryItem createItem(int index) {
      return (tool: AppDestination.matrix, entry: createHistoryEntry(index));
    }

    test('supports value equality', () {
      expect(createItem(1), equals(createItem(1)));
      expect(createItem(1), isNot(createItem(2)));
    });
  });
}
