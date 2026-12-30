/// {@template decomposition}
/// The ways to write a matrix as a product, in the order they are shown.
/// {@endtemplate}
enum Decomposition {
  /// Two triangular matrices, after sorting the rows.
  lu,

  /// A matrix with orthonormal columns and a triangular one.
  qr,

  /// A triangular matrix and its transpose. Only for some matrices.
  cholesky,

  /// The singular values between two matrices with orthonormal columns.
  svd,

  /// The eigenvalues between the eigenvectors and their inverse. Only for
  /// some matrices.
  eigen,
}
