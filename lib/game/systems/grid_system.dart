import '../../models/cell.dart';
import '../../core/constants/game_constants.dart';

/// Manages the game grid data
class GridSystem {
  final int width;
  final int height;
  late List<List<Cell>> grid;

  // Playable area bounds
  final int playableLeft;
  final int playableRight;
  final int playableTop;
  final int playableBottom;

  GridSystem({
    this.width = GameConstants.gridWidth,
    this.height = GameConstants.gridHeight,
    this.playableLeft = GameConstants.playableLeft,
    this.playableRight = GameConstants.playableRight,
    this.playableTop = GameConstants.playableTop,
    this.playableBottom = GameConstants.playableBottom,
  }) {
    grid = List.generate(
      height,
      (y) => List.generate(width, (x) => Cell()),
    );
  }

  /// Check if position is within playable bounds
  bool isInPlayableArea(int x, int y) {
    return x >= playableLeft &&
        x < playableRight &&
        y >= playableTop &&
        y < playableBottom;
  }

  /// Get cell at position
  Cell getCell(int x, int y) {
    return grid[y][x];
  }

  /// Get row at y position
  List<Cell> getRow(int y) {
    return grid[y];
  }

  /// Check if position is within bounds
  bool isValidPosition(int x, int y) {
    return x >= 0 && x < width && y >= 0 && y < height;
  }

  /// Check if cell at position is empty
  bool isCellEmpty(int x, int y) {
    if (!isValidPosition(x, y)) return false;
    return grid[y][x].isEmpty;
  }

  /// Clear cell at position
  void clearCell(int x, int y) {
    if (isValidPosition(x, y)) {
      grid[y][x].clear();
    }
  }

  /// Clear entire grid
  void clearAll() {
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        grid[y][x].clear();
      }
    }
  }

  /// Get total number of non-empty cells
  int get cellCount {
    int count = 0;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        if (grid[y][x].isNotEmpty) count++;
      }
    }
    return count;
  }
}
