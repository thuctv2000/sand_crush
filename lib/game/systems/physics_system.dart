import 'dart:math';
import '../../models/cell.dart';
import '../../core/constants/game_constants.dart';
import 'grid_system.dart';

/// Handles sand physics simulation
class PhysicsSystem {
  final GridSystem gridSystem;
  final Random _random = Random();

  // Settling state - track if sand is still moving
  bool _sandMoved = false;
  int _settleFrames = 0;

  PhysicsSystem({required this.gridSystem});

  /// Returns true if sand has settled (not moving for a while)
  bool get isSandSettled => _settleFrames >= GameConstants.settleThreshold;

  /// Returns true if sand moved this frame
  bool get sandMoved => _sandMoved;

  /// Process physics for one frame
  void update() {
    _sandMoved = false;

    final height = gridSystem.height;
    final width = gridSystem.width;
    final grid = gridSystem.grid;

    // Run physics multiple times per frame for faster falling
    for (int iteration = 0; iteration < GameConstants.physicsIterations; iteration++) {
      for (int y = height - 2; y >= 0; y--) {
        final row = grid[y];
        final rowBelow = grid[y + 1];

        for (int x = 0; x < width; x++) {
          if (row[x].type == CellType.sand) {
            _updateSandParticle(x, y, row, rowBelow, width);
          }
        }
      }
    }

    // Track settling
    if (_sandMoved) {
      _settleFrames = 0;
    } else {
      _settleFrames++;
    }
  }

  void _updateSandParticle(
    int x,
    int y,
    List<Cell> row,
    List<Cell> rowBelow,
    int width,
  ) {
    // 1. Try to move down
    if (rowBelow[x].type == CellType.empty) {
      _swapCells(row[x], rowBelow[x]);
      return;
    }

    // 2. Try to move down-left or down-right
    final canMoveLeft = x > 0 && rowBelow[x - 1].type == CellType.empty;
    final canMoveRight = x < width - 1 && rowBelow[x + 1].type == CellType.empty;

    if (canMoveLeft && canMoveRight) {
      _swapCells(row[x], rowBelow[_random.nextBool() ? x - 1 : x + 1]);
    } else if (canMoveLeft) {
      _swapCells(row[x], rowBelow[x - 1]);
    } else if (canMoveRight) {
      _swapCells(row[x], rowBelow[x + 1]);
    }
  }

  @pragma('vm:prefer-inline')
  void _swapCells(Cell from, Cell to) {
    to.type = from.type;
    to.colorValue = from.colorValue;
    to.baseColorValue = from.baseColorValue;
    from.type = CellType.empty;
    from.colorValue = 0x00000000;
    from.baseColorValue = 0x00000000;
    _sandMoved = true;
  }

  /// Reset settling state
  void resetSettling() {
    _settleFrames = 0;
    _sandMoved = false;
  }
}
