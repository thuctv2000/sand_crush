import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import 'grid_system.dart';
import '../components/grid_renderer.dart';
import 'block_tray.dart';

class SandGame extends FlameGame {
  // Background color - dark brown to match wooden frame
  static const Color _backgroundColor = Color(0xFF2D1810);
  late GridSystem gridSystem;
  double _timeSinceLastTick = 0;
  static const double _tickRate = 0.016; // ~60fps physics
  late double cellSize;

  // Grid configuration - smaller cells = smaller sand particles
  static const int gridWidth = 100;
  static const int gridHeight = 160;

  @override
  FutureOr<void> onLoad() {
    gridSystem = GridSystem(width: gridWidth, height: gridHeight);
    cellSize = size.x / gridSystem.width;

    add(GridRenderer(gridSystem: gridSystem, cellSize: cellSize));
    add(BlockTray());

    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);

    _timeSinceLastTick += dt;
    if (_timeSinceLastTick >= _tickRate) {
      gridSystem.update(_tickRate);
      // Only check for line clears when sand has settled
      if (gridSystem.isSandSettled) {
        gridSystem.checkLines();
      }
      _timeSinceLastTick = 0;
    }
  }

  @override
  Color backgroundColor() => _backgroundColor;
}
