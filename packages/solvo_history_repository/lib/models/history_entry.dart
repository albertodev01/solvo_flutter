import 'package:equatable/equatable.dart';

/// {@template history_entry}
/// A calculation made in the past.
///
/// The texts must not have translated words, because the language of the
/// application can change after they are saved.
/// {@endtemplate}
class HistoryEntry extends Equatable {
  /// {@macro history_entry}
  const new({
    required this.tool,
    required this.input,
    required this.result,
    this.parameters = const {},
  });

  static const _toolKey = 'tool';
  static const _inputKey = 'input';
  static const _resultKey = 'result';
  static const _parametersKey = 'parameters';

  /// The name of the tool that made the calculation.
  final String tool;

  /// What was calculated, as shown to the user, such as `cos(x) - x = 0`.
  final String input;

  /// The main result, as shown to the user, such as `0.739085`.
  final String result;

  /// What the [tool] needs to repeat the calculation, such as the text of each
  /// field exactly as it was typed.
  final Map<String, String> parameters;

  /// Reads an entry written by [toJson], or returns null when [json] is
  /// anything else.
  static HistoryEntry? tryFromJson(Object? json) {
    if (json case {
      _toolKey: final String tool,
      _inputKey: final String input,
      _resultKey: final String result,
      _parametersKey: final Map<Object?, Object?> parameters,
    }) {
      return HistoryEntry(
        tool: tool,
        input: input,
        result: result,
        parameters: parameters.map((key, value) => MapEntry('$key', '$value')),
      );
    }
    return null;
  }

  /// Converts this entry to values that any storage can save.
  Map<String, Object> toJson() => {
    _toolKey: tool,
    _inputKey: input,
    _resultKey: result,
    _parametersKey: parameters,
  };

  @override
  List<Object?> get props => [tool, input, result, parameters];
}
