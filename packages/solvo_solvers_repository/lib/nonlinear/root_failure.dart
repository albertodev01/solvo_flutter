/// {@template root_failure}
/// Why a method didn't find a root.
/// {@endtemplate}
enum RootFailure {
  /// The function has the same sign at both ends of the interval.
  sameSign,

  /// The method reached a point from which it can't continue.
  stopped,

  /// The method used all of its steps.
  outOfSteps,

  /// The guesses converge to a point where the function isn't zero, such as an
  /// asymptote.
  notZero,
}
