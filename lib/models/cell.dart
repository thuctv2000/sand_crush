import 'dart:ui';
import '../core/utils/color_utils.dart';

/// Types of cells in the grid
enum CellType { empty, sand, solid }

/// Represents a single cell in the game grid
class Cell {
  CellType type;
  int colorValue; // Actual display color (may be darker for variation)
  int baseColorValue; // Base color for matching in BFS
  double scale; // For shrinking animation

  Cell({
    this.type = CellType.empty,
    this.colorValue = 0x00000000,
    this.baseColorValue = 0x00000000,
    this.scale = 1.0,
  });

  /// Get color as Color object
  Color get color => Color(colorValue);

  /// Set display color only
  set color(Color c) {
    colorValue = ColorUtils.colorToInt(c);
  }

  /// Set base color (used for BFS matching)
  void setBaseColor(Color c) {
    baseColorValue = ColorUtils.colorToInt(c);
  }

  /// Check if cell is empty
  bool get isEmpty => type == CellType.empty;

  /// Check if cell has content
  bool get isNotEmpty => type != CellType.empty;

  /// Reset cell to empty state
  void clear() {
    type = CellType.empty;
    colorValue = 0x00000000;
    baseColorValue = 0x00000000;
    scale = 1.0;
  }

  /// Copy values from another cell
  void copyFrom(Cell other) {
    type = other.type;
    colorValue = other.colorValue;
    baseColorValue = other.baseColorValue;
    scale = other.scale;
  }
}
