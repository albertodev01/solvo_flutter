import 'package:equatable/equatable.dart';

/// {@template matrix_factor}
/// A matrix calculated from the one of the user, such as its inverse or a
/// factor of a decomposition.
/// {@endtemplate}
class MatrixFactor extends Equatable {
  /// {@macro matrix_factor}
  const new({
    required this.name,
    required this.rows,
  });

  /// The symbol of the matrix, such as `L`.
  final String name;

  /// The values of each row, already formatted.
  final List<List<String>> rows;

  @override
  List<Object?> get props => [name, rows];
}
