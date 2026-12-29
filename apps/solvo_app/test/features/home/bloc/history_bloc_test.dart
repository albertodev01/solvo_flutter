import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

import '../../../utils/history.dart';

class _MockHistoryRepository extends Mock implements HistoryRepository;

void main() {
  final first = createHistoryEntry(1);
  final second = createHistoryEntry(2);
  final firstItem = (tool: AppDestination.polynomial, entry: first);
  final secondItem = (tool: AppDestination.polynomial, entry: second);

  group('HistoryBloc', () {
    late HistoryRepository historyRepository;
    late StreamController<List<HistoryEntry>> changes;

    setUp(() {
      historyRepository = _MockHistoryRepository();
      changes = StreamController<List<HistoryEntry>>.broadcast();
      when(() => historyRepository.entries).thenReturn([first]);
      when(() => historyRepository.changes).thenAnswer((_) => changes.stream);
      when(() => historyRepository.clear()).thenAnswer((_) async {});
    });

    tearDown(() => changes.close());

    HistoryBloc createBloc() {
      return HistoryBloc(historyRepository: historyRepository);
    }

    test('starts empty', () {
      final bloc = createBloc();
      addTearDown(bloc.close);

      expect(bloc.state, const HistoryState());
      verifyZeroInteractions(historyRepository);
    });

    blocTest<HistoryBloc, HistoryState>(
      'shows the history and follows its changes',
      build: createBloc,
      act: (bloc) async {
        bloc.add(const HistoryStarted());
        await pumpEventQueue();
        changes
          ..add([second, first])
          ..add([]);
      },
      expect: () => [
        HistoryState(items: [firstItem]),
        HistoryState(items: [secondItem, firstItem]),
        const HistoryState(),
      ],
      verify: (_) {
        verify(() => historyRepository.entries).called(1);
        verify(() => historyRepository.changes).called(1);
      },
    );

    blocTest<HistoryBloc, HistoryState>(
      'leaves out the calculations of unknown tools',
      setUp: () {
        const unknown = HistoryEntry(tool: 'dice', input: '2d6', result: '7');
        when(() => historyRepository.entries).thenReturn([unknown, first]);
      },
      build: createBloc,
      act: (bloc) => bloc.add(const HistoryStarted()),
      expect: () => [
        HistoryState(items: [firstItem]),
      ],
      verify: (_) => verify(() => historyRepository.entries).called(1),
    );

    blocTest<HistoryBloc, HistoryState>(
      'deletes the history',
      build: createBloc,
      act: (bloc) => bloc.add(const HistoryCleared()),
      expect: () => <HistoryState>[],
      verify: (_) => verify(() => historyRepository.clear()).called(1),
    );
  });
}
