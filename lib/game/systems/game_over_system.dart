import 'dart:ui';
import '../../models/cell.dart';
import '../../core/constants/game_constants.dart';
import 'grid_system.dart';

/// Handles game over detection and animation
class GameOverSystem {
  final GridSystem gridSystem;

  bool _isGameOver = false;
  bool _isAnimating = false;
  int _animationRow = 0;

  // Callback when game over animation completes
  void Function()? onGameOverComplete;

  GameOverSystem({required this.gridSystem});

  /// Returns true if game is over
  bool get isGameOver => _isGameOver;

  /// Returns true if game over animation is playing
  bool get isAnimating => _isAnimating;

  /// Check if any sand has crossed the game over line
  bool checkGameOver() {
    if (_isGameOver) return true;

    final grid = gridSystem.grid;
    final left = gridSystem.playableLeft;
    final right = gridSystem.playableRight;
    final lineY = GameConstants.gameOverLineY;

    // Check if any sand is at or above the game over line
    for (int y = gridSystem.playableTop; y <= lineY; y++) {
      for (int x = left; x < right; x++) {
        if (grid[y][x].type == CellType.sand) {
          _triggerGameOver();
          return true;
        }
      }
    }

    return false;
  }

  void _triggerGameOver() {
    _isGameOver = true;
    _isAnimating = true;
    _animationRow = gridSystem.playableTop;
  }

  /// Update game over animation (call each frame)
  void update() {
    if (!_isAnimating) return;

    final grid = gridSystem.grid;
    final left = gridSystem.playableLeft;
    final right = gridSystem.playableRight;
    final bottom = gridSystem.playableBottom;

    // Turn sand to white for current row
    const whiteColor = Color(0xFFFFFFFF);
    const rowsPerFrame = 2; // Speed of animation

    for (int i = 0; i < rowsPerFrame && _animationRow < bottom; i++) {
      for (int x = left; x < right; x++) {
        final cell = grid[_animationRow][x];
        if (cell.type == CellType.sand) {
          cell.color = whiteColor;
          cell.setBaseColor(whiteColor);
        }
      }
      _animationRow++;
    }

    // Check if animation is complete
    if (_animationRow >= bottom) {
      _isAnimating = false;
      onGameOverComplete?.call();
    }
  }

  /// Reset game over state
  void reset() {
    _isGameOver = false;
    _isAnimating = false;
    _animationRow = 0;
  }
}
