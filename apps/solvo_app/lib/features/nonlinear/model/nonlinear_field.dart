/// {@template nonlinear_field}
/// The parts of a nonlinear equation that the user types.
/// {@endtemplate}
enum NonlinearField {
  /// The function whose root is needed.
  function,

  /// The only starting point, or the first of two.
  firstStart,

  /// The second starting point, for the methods that need it.
  secondStart,

  /// How precise the root must be.
  tolerance,

  /// How many steps the method can make.
  maxSteps,
}
