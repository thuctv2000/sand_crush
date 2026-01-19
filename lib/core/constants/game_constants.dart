/// Game configuration constants
abstract class GameConstants {
  // Grid dimensions
  static const int gridWidth = 100;
  static const int gridHeight = 160;

  // Physics
  static const double tickRate = 0.016; // ~60fps physics
  static const int physicsIterations = 3; // Iterations per frame for faster falling

  // Settling detection
  static const int settleThreshold = 10; // Frames to wait before checking lines

  // Block configuration
  static const int blockScale = 8; // Each tetromino cell becomes NxN sand particles

  // Clearing animation
  static const int columnsPerBatch = 3; // Columns to clear per batch
  static const double shrinkSpeed = 0.5; // Speed of shrink animation
}
