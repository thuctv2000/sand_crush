import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import '../core/constants/game_constants.dart';
import '../core/constants/theme_constants.dart';
import 'systems/grid_system.dart';
import 'systems/physics_system.dart';
import 'systems/clear_system.dart';
import 'components/grid_renderer.dart';
import 'components/block_tray.dart';

/// Main game class
class SandGame extends FlameGame {
  late GridSystem gridSystem;
  late PhysicsSystem physicsSystem;
  late ClearSystem clearSystem;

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

    // Calculate cell size
    cellSize = size.x / gridSystem.width;

    // Add components
    add(GridRenderer(gridSystem: gridSystem, cellSize: cellSize));
    add(BlockTray());

    // Setup clear callback
    clearSystem.onLinesCleared = (cellsCleared) {
      // TODO: Update score based on cells cleared
    };

    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    _timeSinceLastTick += dt;
    if (_timeSinceLastTick >= GameConstants.tickRate) {
      // Process clearing animation first
      if (clearSystem.isClearing) {
        clearSystem.update();
      } else {
        // Process physics
        physicsSystem.update();

        // Check for line clears when sand has settled
        if (physicsSystem.isSandSettled) {
          clearSystem.checkLines();
        }
      }

      _timeSinceLastTick = 0;
    }
  }

  @override
  Color backgroundColor() => ThemeConstants.backgroundColor;
}
