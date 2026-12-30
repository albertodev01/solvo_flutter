import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/int_extension.dart';

/// {@template polynomial_root}
/// A root of a polynomial.
/// {@endtemplate}
class PolynomialRoot extends Equatable {
  /// {@macro polynomial_root}
  const new({
    required this.value,
    required this.index,
    this.multiplicity = 1,
  });

  /// How many digits the root is rounded to where there is enough space, as in
  /// the nonlinear equations.
  static const _digits = 10;

  /// The exact position of the root.
  final Complex value;

  /// The position in the list of all the roots, starting from 1 and counting
  /// repeated roots as many times as they appear.
  final int index;

  /// How many times the root appears.
  final int multiplicity;

  /// Whether the root is a real number.
  bool get isReal => value.imaginary == 0;

  /// The root with its name, such as `x₁ = 0.7390851332`.
  String get text => _withName(value.format(digits: _digits));

  /// The same as [text] with fewer digits, for the graph.
  String get shortText => _withName(value.format());

  /// The root without its name, such as `1 (×2)` when it appears twice.
  String get summary {
    final text = value.format();
    return multiplicity == 1 ? text : '$text ($multiplicityText)';
  }

  /// How many times the root appears, such as `×2`.
  String get multiplicityText => '×$multiplicity';

  String _withName(String text) => 'x${index.toSubscript()} = $text';

  @override
  List<Object?> get props => [value, index, multiplicity];
}
