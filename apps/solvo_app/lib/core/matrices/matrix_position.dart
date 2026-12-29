/// The place of a cell in a matrix, where the first row and the first column
/// are 0.
typedef MatrixPosition = ({int row, int column});

/// Called when the user types [text] in the cell at [position].
typedef MatrixCellCallback = void Function(
  MatrixPosition position,
  String text,
);
