import 'package:flutter/widgets.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template guess_table}
/// Every guess of a method, with the value of the function there.
/// {@endtemplate}
class GuessTable extends StatelessWidget {
  /// {@macro guess_table}
  const new({
    required this.guesses,
    this.scrollable = false,
    super.key,
  });

  /// The guesses, from the first to the last.
  final List<RootGuess> guesses;

  /// Whether the guesses scroll below the header when they don't fit, which
  /// needs a limited height.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    return ResultTable(
      columnFlexes: const [1, 5, 4],
      headers: const ['n', 'xₙ', 'f(xₙ)'],
      rows: guesses.map((guess) {
        return [
          (text: '${guess.index}', emphasized: false),
          (text: NonlinearSolution.formatX(guess), emphasized: true),
          (text: NonlinearSolution.formatY(guess), emphasized: false),
        ];
      }).toList(),
      scrollable: scrollable,
    );
  }
}
