import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'sand_game.dart';
import 'draggable_block.dart';
import 'tetromino_shapes.dart';

class BlockTray extends PositionComponent with HasGameRef<SandGame> {
  final Random _random = Random();
  final List<DraggableBlock?> slots = [null, null, null];

  // Tray configuration
  final double slotSpacing = 20.0;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // Position at bottom of screen
    size = Vector2(gameRef.size.x, 150); // Height for tray
    position = Vector2(0, gameRef.size.y - size.y);

    // Initial fill
    refill();
  }

  void refill() {
    for (int i = 0; i < 3; i++) {
      if (slots[i] == null) {
        _spawnBlock(i);
      }
    }
  }

  void _spawnBlock(int slotIndex) {
    final shapes = [
      Tetromino.I,
      Tetromino.O,
      Tetromino.T,
      Tetromino.L,
      Tetromino.J,
      Tetromino.S,
      Tetromino.Z
    ];
    final shape = shapes[_random.nextInt(shapes.length)];

    // Scale factor for blocks (each tetromino cell becomes NxN sand particles)
    final block = DraggableBlock(
      tetromino: shape,
      gridSystem: gameRef.gridSystem,
      blockScale: 8, // Increased for larger grid
      onPlace: () {
        slots[slotIndex] = null;
        _checkRefill();
      },
      onReturn: () {
        // Just visual return
      },
    );

    // Position safely
    double slotWidth = size.x / 3;

    // We want to center the block in the slot
    // We can't know size until block loads?
    // Actually DraggableBlock calculates size in constructor init now?
    // No, it does in onLoad. But we can estimate.
    // Let's set position after adding.

    add(block);
    slots[slotIndex] = block;

    // Correct position when it loads?
    // Or just set it now.
    // block.position will be relative to Tray.
    // Centering logic might be tricky without size.
    // Let's approximate.
    block.position = Vector2(slotWidth * slotIndex, 20);
  }

  void _checkRefill() {
    if (slots.every((b) => b == null)) {
      refill();
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw background
    canvas.drawRect(
        size.toRect(), Paint()..color = Colors.grey.withOpacity(0.2));
  }
}
