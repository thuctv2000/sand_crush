import 'dart:ui';
import 'package:flame/components.dart';
import '../game/grid_system.dart';

class GridRenderer extends PositionComponent {
  final GridSystem gridSystem;
  final double cellSize;
  final Paint _paint = Paint();

  GridRenderer({required this.gridSystem, required this.cellSize});

  // Gap between cells (creates visible separation between sand particles)
  static const double _cellGap = 0.3;

  @override
  void render(Canvas canvas) {
    final grid = gridSystem.grid;
    final height = gridSystem.height;
    final width = gridSystem.width;
    final innerSize = cellSize - _cellGap; // Size of each cell minus gap

    // Group cells by color for batch rendering
    final colorGroups = <int, List<Rect>>{};

    for (int y = 0; y < height; y++) {
      final row = grid[y];
      final baseY = y * cellSize;

      for (int x = 0; x < width; x++) {
        final cell = row[x];
        if (cell.type == CellType.empty) continue;

        final scale = cell.scale;
        final scaledInnerSize = innerSize * scale;
        // Center the scaled cell within the cell space (accounting for gap)
        final gapOffset = _cellGap * 0.5;
        final scaleOffset = (innerSize - scaledInnerSize) * 0.5;

        final rect = Rect.fromLTWH(
          x * cellSize + gapOffset + scaleOffset,
          baseY + gapOffset + scaleOffset,
          scaledInnerSize,
          scaledInnerSize,
        );

        final colorValue = cell.colorValue;
        (colorGroups[colorValue] ??= []).add(rect);
      }
    }

    // Draw each color group in one batch
    for (final entry in colorGroups.entries) {
      _paint.color = Color(entry.key);
      for (final rect in entry.value) {
        canvas.drawRect(rect, _paint);
      }
    }
  }
}
