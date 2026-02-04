import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/text.dart';
import '../../models/cell.dart';
import '../../core/constants/game_constants.dart';
import '../../core/constants/theme_constants.dart';
import '../systems/grid_system.dart';

/// Renders the game grid
class GridRenderer extends PositionComponent {
  final GridSystem gridSystem;
  final double cellSize;
  final Paint _paint = Paint();
  final Paint _linePaint = Paint();

  bool showGameOverText = false;
  late TextComponent _gameOverText;

  GridRenderer({required this.gridSystem, required this.cellSize}) {
    _linePaint.color = const Color(0xFFFF0000);
    _linePaint.strokeWidth = 2.0;
    _linePaint.style = PaintingStyle.stroke;
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();

    final textPaint = TextPaint(
      style: const TextStyle(
        color: Color(0xFFFF0000),
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
    );

    _gameOverText = TextComponent(
      text: 'GAME OVER',
      textRenderer: textPaint,
      anchor: Anchor.center,
      position: Vector2(
        gridSystem.width * cellSize / 2,
        gridSystem.height * cellSize / 2,
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    final grid = gridSystem.grid;
    final height = gridSystem.height;
    final width = gridSystem.width;
    final innerSize = cellSize - ThemeConstants.cellGap;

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
        final gapOffset = ThemeConstants.cellGap * 0.5;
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

    // Draw game over line
    final lineY = GameConstants.gameOverLineY * cellSize;
    final lineLeft = gridSystem.playableLeft * cellSize;
    final lineRight = gridSystem.playableRight * cellSize;
    canvas.drawLine(
      Offset(lineLeft, lineY),
      Offset(lineRight, lineY),
      _linePaint,
    );

    // Draw game over text
    if (showGameOverText) {
      _gameOverText.render(canvas);
    }
  }
}
