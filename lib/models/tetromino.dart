import 'package:flutter/material.dart';

/// Represents a tetromino shape with its configuration
class Tetromino {
  final List<List<int>> shape; // 1 = solid, 0 = empty
  final Color color;

  const Tetromino({required this.shape, required this.color});

  /// Get width of the shape
  int get width => shape.isNotEmpty ? shape[0].length : 0;

  /// Get height of the shape
  int get height => shape.length;

  // Standard Tetromino shapes
  static const Tetromino I = Tetromino(
    shape: [
      [1],
      [1],
      [1],
      [1],
    ],
    color: Colors.cyan,
  );

  static const Tetromino O = Tetromino(
    shape: [
      [1, 1],
      [1, 1],
    ],
    color: Colors.yellow,
  );

  static const Tetromino T = Tetromino(
    shape: [
      [1, 1, 1],
      [0, 1, 0],
    ],
    color: Colors.purple,
  );

  static const Tetromino L = Tetromino(
    shape: [
      [1, 0],
      [1, 0],
      [1, 1],
    ],
    color: Colors.orange,
  );

  static const Tetromino J = Tetromino(
    shape: [
      [0, 1],
      [0, 1],
      [1, 1],
    ],
    color: Colors.blue,
  );

  static const Tetromino S = Tetromino(
    shape: [
      [0, 1, 1],
      [1, 1, 0],
    ],
    color: Colors.green,
  );

  static const Tetromino Z = Tetromino(
    shape: [
      [1, 1, 0],
      [0, 1, 1],
    ],
    color: Colors.red,
  );

  /// Get all standard shapes
  static const List<Tetromino> allShapes = [I, O, T, L, J, S, Z];
}
