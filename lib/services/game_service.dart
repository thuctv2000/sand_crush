import '../models/game_state.dart';

/// Service to coordinate game logic and state
class GameService {
  static final GameService _instance = GameService._internal();
  factory GameService() => _instance;
  GameService._internal();

  final GameState _state = GameState();

  /// Get current game state
  GameState get state => _state;

  /// Get current score
  int get score => _state.score;

  /// Get current level
  int get level => _state.level;

  /// Check if game is playing
  bool get isPlaying => _state.isPlaying;

  /// Add score for cleared cells
  void addScoreForClearedCells(int cellsCleared) {
    // Base score: 10 points per cell, multiplied by level
    final basePoints = cellsCleared * 10;
    _state.addScore(basePoints);
  }

  /// Add score for placing a block
  void addScoreForBlockPlaced() {
    _state.addScore(5);
  }

  /// Record lines cleared
  void recordLinesCleared(int count) {
    _state.addLinesCleared(count);
  }

  /// Pause the game
  void pause() {
    _state.pause();
  }

  /// Resume the game
  void resume() {
    _state.resume();
  }

  /// End the game
  void gameOver() {
    _state.gameOver();
  }

  /// Reset game state for new game
  void reset() {
    _state.reset();
  }
}
