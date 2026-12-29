// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/history.dart';

void main() {
  group('HistoryState', () {
    List<HistoryItem> createItems() => [
      (tool: AppDestination.polynomial, entry: createHistoryEntry(1)),
    ];

    test('supports value equality', () {
      expect(HistoryState(), equals(HistoryState()));
      expect(
        HistoryState(items: createItems()),
        equals(HistoryState(items: createItems())),
      );
    });

    test('props are correct', () {
      expect(HistoryState(items: createItems()).props, [createItems()]);
    });

    test('copyWith without arguments returns an equal copy', () {
      final state = HistoryState(items: createItems());

      expect(state.copyWith(), equals(state));
    });

    test('copyWith replaces every field', () {
      final state = HistoryState().copyWith(items: createItems());

      expect(state.items, createItems());
    });
  });
}
