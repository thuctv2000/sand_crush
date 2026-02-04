import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' show Curves, VoidCallback;
import '../../models/cell.dart';
import '../../models/tetromino.dart';
import '../../core/constants/theme_constants.dart';
import '../../core/utils/color_utils.dart';
import '../../services/audio_service.dart';
import '../systems/grid_system.dart';
import '../sand_game.dart';

/// A draggable tetromino block that can be placed on the grid
class DraggableBlock extends PositionComponent
    with DragCallbacks, HasGameReference<SandGame> {
  final Tetromino tetromino;
  final GridSystem gridSystem;
  final int blockScale;
  final VoidCallback onPlace;
  final VoidCallback onReturn;

  late List<List<int>> _scaledShape;
  late List<List<bool>> _darkParticles;
  Vector2 _dragStartPos = Vector2.zero();
  Vector2 _liftedPosition = Vector2.zero();
  bool _isDragging = false;
  final AudioService _audio = AudioService();
  final Random _random = Random();

  // Offset from bottom of grid where block appears when lifted
  static const double _liftOffset = 60.0;

  DraggableBlock({
    required this.tetromino,
    required this.gridSystem,
    required this.onPlace,
    required this.onReturn,
    this.blockScale = 5,
  }) {
    _scaledShape = _scaleShape(tetromino.shape, blockScale);
    // Pre-compute which particles will be dark (20% chance)
    _darkParticles = List.generate(
      _scaledShape.length,
      (y) => List.generate(
        _scaledShape[y].length,
        (x) => _scaledShape[y][x] != 0 && _random.nextDouble() < 0.2,
      ),
    );
  }

  static List<List<int>> _scaleShape(List<List<int>> shape, int scale) {
    List<List<int>> newShape = [];
    for (var row in shape) {
      List<int> newRow = [];
      for (var cell in row) {
        for (int i = 0; i < scale; i++) {
          newRow.add(cell);
        }
      }
      for (int i = 0; i < scale; i++) {
        newShape.add(List<int>.from(newRow));
      }
    }
    return newShape;
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    size = Vector2(
      _scaledShape[0].length * game.cellSize,
      _scaledShape.length * game.cellSize,
    );
  }

  @override
  void onDragStart(DragStartEvent event) {
    // Don't allow dragging if game is over
    if (game.gameOverSystem.isGameOver) {
      return;
    }

    _isDragging = true;
    _dragStartPos = position.clone();
    priority = 100;
    scale = Vector2.all(1.0);

    // Calculate lifted position - move block up into grid area
    final parentPos = (parent is PositionComponent)
        ? (parent as PositionComponent).position
        : Vector2.zero();
    final gridHeight = gridSystem.height * game.cellSize;
    final blockHeight = size.y;

    // Position block near bottom of grid, centered horizontally on drag point
    final targetY = gridHeight - blockHeight - _liftOffset - parentPos.y;
    final targetX = position.x; // Keep same X initially

    _liftedPosition = Vector2(targetX, targetY);
    position = _liftedPosition.clone();

    super.onDragStart(event);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_isDragging) {
      position += event.localDelta;

      // Get parent position for absolute coordinate calculation
      final parentPos = (parent is PositionComponent)
          ? (parent as PositionComponent).position
          : Vector2.zero();

      // Calculate grid boundaries
      final gridWidth = gridSystem.width * game.cellSize;
      final blockWidth = size.x;

      // Clamp horizontal position (walls on both sides)
      final minX = -parentPos.x;
      final maxX = gridWidth - blockWidth - parentPos.x;
      position.x = position.x.clamp(minX, maxX);

      // Clamp vertical position (only top of grid, allow dragging down to tray)
      final minY = -parentPos.y;
      if (position.y < minY) {
        position.y = minY;
      }
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    _isDragging = false;
    priority = 0;

    if (_tryPlace()) {
      _audio.playBlockPlace();
      onPlace();
      removeFromParent();
    } else {
      _audio.playBlockDrop();
      add(
        MoveEffect.to(
          _dragStartPos,
          EffectController(duration: 0.2, curve: Curves.easeOut),
          onComplete: () => onReturn(),
        ),
      );
    }
    super.onDragEnd(event);
  }

  bool _tryPlace() {
    Vector2 absolutePosition = absolutePositionOf(Vector2.zero());

    int startGx = (absolutePosition.x / game.cellSize).round();
    int startGy = (absolutePosition.y / game.cellSize).round();

    // Bounds check
    if (startGx < 0 || startGx + _scaledShape[0].length > gridSystem.width) {
      return false;
    }
    if (startGy < 0 || startGy + _scaledShape.length > gridSystem.height) {
      return false;
    }

    // Collision check
    for (int y = 0; y < _scaledShape.length; y++) {
      for (int x = 0; x < _scaledShape[y].length; x++) {
        if (_scaledShape[y][x] != 0) {
          int gx = startGx + x;
          int gy = startGy + y;
          if (gridSystem.grid[gy][gx].type != CellType.empty) {
            return false;
          }
        }
      }
    }

    // Place it using pre-computed dark particle pattern
    final baseColor = tetromino.color;
    final darkColor = ColorUtils.darkenColor(baseColor, 0.7);

    for (int y = 0; y < _scaledShape.length; y++) {
      for (int x = 0; x < _scaledShape[y].length; x++) {
        if (_scaledShape[y][x] != 0) {
          final cell = gridSystem.grid[startGy + y][startGx + x];
          cell.type = CellType.sand;
          cell.setBaseColor(baseColor);
          cell.color = _darkParticles[y][x] ? darkColor : baseColor;
        }
      }
    }
    return true;
  }

  @override
  void render(Canvas canvas) {
    if (!isMounted) return;

    final cellSize = game.cellSize;
    final baseColor = tetromino.color;
    final innerSize = cellSize - ThemeConstants.cellGap;
    final gapOffset = ThemeConstants.cellGap * 0.5;

    final darkColor = ColorUtils.darkenColor(baseColor, 0.7);
    final paint = Paint();

    for (int y = 0; y < _scaledShape.length; y++) {
      for (int x = 0; x < _scaledShape[y].length; x++) {
        if (_scaledShape[y][x] != 0) {
          paint.color = _darkParticles[y][x] ? darkColor : baseColor;

          canvas.drawRect(
            Rect.fromLTWH(
              x * cellSize + gapOffset,
              y * cellSize + gapOffset,
              innerSize,
              innerSize,
            ),
            paint,
          );
        }
      }
    }
  }
}
