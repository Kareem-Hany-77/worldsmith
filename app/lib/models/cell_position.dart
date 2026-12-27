/// A cell of the world grid (x across, y down).
class CellPosition {
  const CellPosition(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) => other is CellPosition && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}
