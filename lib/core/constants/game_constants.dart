/// Game configuration constants
abstract class GameConstants {
  // Grid dimensions
  static const int gridWidth = 100;
  static const int gridHeight = 160;

  // Playable area bounds (the frame where sand can fall and be cleared)
  // Sand outside this area won't fall or be considered for clearing
  static const int playableLeft = 0;
  static const int playableRight = gridWidth; // exclusive
  static const int playableTop = 0;
  static const int playableBottom = gridHeight; // exclusive

  // Derived playable dimensions
  static const int playableWidth = playableRight - playableLeft;
  static const int playableHeight = playableBottom - playableTop;

  // Game over line (distance from top of playable area)
  static const int gameOverLineY = playableTop + 30;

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
