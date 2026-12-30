/// {@template system_method}
/// The ways to solve a system of linear equations, in the order they are
/// shown.
///
/// The names are in the saved calculations: changing them loses the choice.
/// {@endtemplate}
enum SystemMethod {
  /// Removes the unknowns one by one from the equations.
  gauss('Gauss'),

  /// Writes the matrix as a lower triangular one by an upper triangular one.
  lu('LU'),

  /// Like [lu], for the matrices where the two factors are one the transpose of
  /// the other.
  cholesky('Cholesky'),

  /// Calculates every unknown from the values of the previous step.
  jacobi('Jacobi', isIterative: true),

  /// Like [jacobi], but it uses the new values as soon as it has them.
  gaussSeidel('Gauss–Seidel', isIterative: true),

  /// Like [gaussSeidel], but it makes longer or shorter steps.
  sor('SOR', isIterative: true);

  /// {@macro system_method}
  new(this.label, {this.isIterative = false});

  /// The name, which is the same in every language.
  final String label;

  /// Whether the method starts from some values and improves them step by step,
  /// instead of calculating the solution directly.
  final bool isIterative;

  /// Whether the method needs to know how long its steps are.
  bool get hasRelaxation => this == sor;
}
