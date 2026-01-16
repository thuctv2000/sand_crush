import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'grid_system.dart';
import 'sand_game.dart';
import 'tetromino_shapes.dart';
import '../audio/audio_manager.dart';

class DraggableBlock extends PositionComponent
    with DragCallbacks, HasGameRef<SandGame> {
  final Tetromino tetromino;
  final GridSystem gridSystem;
  final int blockScale;
  final VoidCallback onPlace;
  final VoidCallback onReturn;

  late List<List<int>> _scaledShape;
  late List<List<bool>> _darkParticles; // Pre-computed dark particle pattern
  Vector2 _dragStartPos = Vector2.zero();
  bool _isDragging = false;
  final AudioManager _audio = AudioManager();
  final Random _random = Random();

  // Visual constants (same as GridRenderer)
  static const double _cellGap = 0.3;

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
    // Assuming gameRef.cellSize is available
    size = Vector2(
      _scaledShape[0].length * gameRef.cellSize,
      _scaledShape.length * gameRef.cellSize,
    );
  }

  @override
  void onDragStart(DragStartEvent event) {
    _isDragging = true;
    _dragStartPos = position.clone();
    priority = 100; // Bring to front
    // Make it look picked up (standard scale is already applied via constructor logic)
    scale = Vector2.all(1.0);
    super.onDragStart(event);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_isDragging) {
      position += event.localDelta;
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
      // Return to start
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
    // Convert local position to absolute global position
    Vector2 absolutePosition = absolutePositionOf(Vector2.zero());

    // Grid alignment
    int startGx = (absolutePosition.x / gameRef.cellSize).round();
    int startGy = (absolutePosition.y / gameRef.cellSize).round();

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

    // Place it using pre-computed dark particle pattern (matches preview)
    final baseColor = tetromino.color;
    final darkColor = Color.fromARGB(
      255,
      (baseColor.r * 255 * 0.7).round(),
      (baseColor.g * 255 * 0.7).round(),
      (baseColor.b * 255 * 0.7).round(),
    );

    for (int y = 0; y < _scaledShape.length; y++) {
      for (int x = 0; x < _scaledShape[y].length; x++) {
        if (_scaledShape[y][x] != 0) {
          final cell = gridSystem.grid[startGy + y][startGx + x];
          cell.type = CellType.sand;
          // Set base color for BFS matching (same for all particles)
          cell.setBaseColor(baseColor);
          // Set display color (may be darker for visual variety)
          cell.color = _darkParticles[y][x] ? darkColor : baseColor;
        }
      }
    }
    return true;
  }

  @override
  void render(Canvas canvas) {
    if (!isMounted) return;

    final cellSize = gameRef.cellSize;
    final baseColor = tetromino.color;
    final innerSize = cellSize - _cellGap;
    final gapOffset = _cellGap * 0.5;

    // Pre-compute dark color
    final darkColor = Color.fromARGB(
      255,
      (baseColor.r * 255 * 0.7).round(),
      (baseColor.g * 255 * 0.7).round(),
      (baseColor.b * 255 * 0.7).round(),
    );

    final paint = Paint();

    for (int y = 0; y < _scaledShape.length; y++) {
      for (int x = 0; x < _scaledShape[y].length; x++) {
        if (_scaledShape[y][x] != 0) {
          // Use pre-computed dark pattern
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
