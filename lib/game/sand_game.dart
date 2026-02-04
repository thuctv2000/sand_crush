import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import '../core/constants/game_constants.dart';
import '../core/constants/theme_constants.dart';
import 'systems/grid_system.dart';
import 'systems/physics_system.dart';
import 'systems/clear_system.dart';
import 'systems/game_over_system.dart';
import 'components/grid_renderer.dart';
import 'components/block_tray.dart';

/// Main game class
class SandGame extends FlameGame {
  late GridSystem gridSystem;
  late PhysicsSystem physicsSystem;
  late ClearSystem clearSystem;
  late GameOverSystem gameOverSystem;
  late GridRenderer gridRenderer;
  late BlockTray blockTray;

  double _timeSinceLastTick = 0;
  late double cellSize;

  @override
  FutureOr<void> onLoad() {
    // Initialize systems
    gridSystem = GridSystem(
      width: GameConstants.gridWidth,
      height: GameConstants.gridHeight,
    );
    physicsSystem = PhysicsSystem(gridSystem: gridSystem);
    clearSystem = ClearSystem(gridSystem: gridSystem);
    gameOverSystem = GameOverSystem(gridSystem: gridSystem);

    // Calculate cell size
    cellSize = size.x / gridSystem.width;

    // Add components
    gridRenderer = GridRenderer(gridSystem: gridSystem, cellSize: cellSize);
    blockTray = BlockTray();
    add(gridRenderer);
    add(blockTray);

    // Setup clear callback
    clearSystem.onLinesCleared = (cellsCleared) {
      // TODO: Update score based on cells cleared
    };

    // Setup game over callback
    gameOverSystem.onGameOverComplete = () {
      gridRenderer.showGameOverText = true;
    };

    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Don't update game logic if game is over and animation is complete
    if (gameOverSystem.isGameOver && !gameOverSystem.isAnimating) {
      return;
    }

    _timeSinceLastTick += dt;
    if (_timeSinceLastTick >= GameConstants.tickRate) {
      // Process game over animation
      if (gameOverSystem.isAnimating) {
        gameOverSystem.update();
        _timeSinceLastTick = 0;
        return;
      }

      // Process clearing animation first
      if (clearSystem.isClearing) {
        clearSystem.update();
      } else {
        // Process physics
        physicsSystem.update();

        // Check for line clears when sand has settled
        if (physicsSystem.isSandSettled) {
          clearSystem.checkLines();

          // Check for game over after sand settles
          gameOverSystem.checkGameOver();
        }
      }

      _timeSinceLastTick = 0;
    }
  }

  @override
  Color backgroundColor() => ThemeConstants.backgroundColor;
}
