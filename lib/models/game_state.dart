/// Game status enum
enum GameStatus { playing, paused, gameOver }

/// Represents the current state of the game
class GameState {
  int score;
  int level;
  int linesCleared;
  GameStatus status;

  GameState({
    this.score = 0,
    this.level = 1,
    this.linesCleared = 0,
    this.status = GameStatus.playing,
  });

  /// Check if game is currently playing
  bool get isPlaying => status == GameStatus.playing;

  /// Check if game is paused
  bool get isPaused => status == GameStatus.paused;

  /// Check if game is over
  bool get isGameOver => status == GameStatus.gameOver;

  /// Add score with level multiplier
  void addScore(int points) {
    score += points * level;
  }

  /// Increment lines cleared and check for level up
  void addLinesCleared(int lines) {
    linesCleared += lines;
    // Level up every 10 lines
    level = (linesCleared ~/ 10) + 1;
  }

  /// Reset game state
  void reset() {
    score = 0;
    level = 1;
    linesCleared = 0;
    status = GameStatus.playing;
  }

  /// Pause the game
  void pause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
    }
  }

  /// Resume the game
  void resume() {
    if (status == GameStatus.paused) {
      status = GameStatus.playing;
    }
  }

  /// End the game
  void gameOver() {
    status = GameStatus.gameOver;
  }
}
