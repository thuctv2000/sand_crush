import 'dart:typed_data';
import '../../models/cell.dart';
import '../../core/constants/game_constants.dart';
import '../../services/audio_service.dart';
import 'grid_system.dart';

/// Handles line clearing logic with BFS and animation
class ClearSystem {
  final GridSystem gridSystem;
  final AudioService _audio = AudioService();

  // Clearing state
  final List<int> _clearingCellsX = [];
  final List<int> _clearingCellsY = [];
  final List<int> _connectedCellsX = [];
  final List<int> _connectedCellsY = [];
  int _connectedIndex = 0;

  // Reusable buffers for BFS (avoid allocation each frame)
  late final Int32List _visitedBitmap;
  late final Int32List _queueX;
  late final Int32List _queueY;

  // Callback for when lines are cleared
  void Function(int cellsCleared)? onLinesCleared;

  ClearSystem({required this.gridSystem}) {
    final totalCells = gridSystem.width * gridSystem.height;
    _visitedBitmap = Int32List((totalCells + 31) >> 5);
    _queueX = Int32List(totalCells);
    _queueY = Int32List(totalCells);
  }

  /// Check if currently clearing
  bool get isClearing =>
      _clearingCellsX.isNotEmpty || _connectedCellsX.isNotEmpty;

  /// Process clearing animation
  void update() {
    if (!isClearing) return;
    _processClearingAnimation();
  }

  void _processClearingAnimation() {
    int writeIdx = 0;
    double minScale = 1.0;
    final grid = gridSystem.grid;

    // Animate currently clearing cells
    for (int i = 0; i < _clearingCellsX.length; i++) {
      final x = _clearingCellsX[i];
      final y = _clearingCellsY[i];
      final cell = grid[y][x];

      if (cell.type != CellType.empty && cell.scale > 0) {
        cell.scale -= GameConstants.shrinkSpeed;
        if (cell.scale <= 0) {
          cell.scale = 1.0;
          cell.type = CellType.empty;
          cell.colorValue = 0x00000000;
        } else {
          _clearingCellsX[writeIdx] = x;
          _clearingCellsY[writeIdx] = y;
          writeIdx++;
          if (cell.scale < minScale) minScale = cell.scale;
        }
      }
    }

    // Trim lists
    _clearingCellsX.length = writeIdx;
    _clearingCellsY.length = writeIdx;

    // Add next batch when current batch is mostly shrunk
    if (minScale < 0.5 && _connectedCellsX.isNotEmpty) {
      _addNextClearingBatch();
      if (_clearingCellsX.isNotEmpty) {
        _audio.playLineClearSweep();
      }
    }

    // Also add if current batch is empty but we have more to clear
    if (writeIdx == 0 && _connectedCellsX.isNotEmpty) {
      _addNextClearingBatch();
    }
  }

  void _addNextClearingBatch() {
    if (_connectedIndex >= _connectedCellsX.length) {
      // All connected cells have been processed
      final cellsCleared = _connectedCellsX.length;
      _connectedCellsX.clear();
      _connectedCellsY.clear();
      _connectedIndex = 0;
      onLinesCleared?.call(cellsCleared);
      return;
    }

    // Find the next few columns worth of cells
    int startX = _connectedCellsX[_connectedIndex];
    int maxX = startX + GameConstants.columnsPerBatch;

    while (_connectedIndex < _connectedCellsX.length &&
        _connectedCellsX[_connectedIndex] < maxX) {
      _clearingCellsX.add(_connectedCellsX[_connectedIndex]);
      _clearingCellsY.add(_connectedCellsY[_connectedIndex]);
      _connectedIndex++;
    }
  }

  /// Check for complete lines and start clearing animation
  void checkLines() {
    if (isClearing) return;

    final height = gridSystem.height;
    final grid = gridSystem.grid;

    // Collect unique BASE colors on left edge
    final leftEdgeColors = <int>{};
    for (int y = 0; y < height; y++) {
      final cell = grid[y][0];
      if (cell.type != CellType.empty) {
        leftEdgeColors.add(cell.baseColorValue);
      }
    }

    // Check each color for left-to-right connection
    for (final baseColor in leftEdgeColors) {
      if (_findConnectedCells(baseColor)) {
        _sortConnectedCellsByX();
        _connectedIndex = 0;
        _addNextClearingBatch();
        _audio.playLineClear();
        return;
      }
    }
  }

  void _sortConnectedCellsByX() {
    for (int i = 1; i < _connectedCellsX.length; i++) {
      int keyX = _connectedCellsX[i];
      int keyY = _connectedCellsY[i];
      int j = i - 1;
      while (j >= 0 && _connectedCellsX[j] > keyX) {
        _connectedCellsX[j + 1] = _connectedCellsX[j];
        _connectedCellsY[j + 1] = _connectedCellsY[j];
        j--;
      }
      _connectedCellsX[j + 1] = keyX;
      _connectedCellsY[j + 1] = keyY;
    }
  }

  bool _findConnectedCells(int baseColorValue) {
    final width = gridSystem.width;
    final height = gridSystem.height;
    final grid = gridSystem.grid;

    // Clear visited bitmap
    _visitedBitmap.fillRange(0, _visitedBitmap.length, 0);
    _connectedCellsX.clear();
    _connectedCellsY.clear();

    int queueHead = 0;
    int queueTail = 0;

    // Add starting points on left edge
    for (int y = 0; y < height; y++) {
      final cell = grid[y][0];
      if (cell.type != CellType.empty && cell.baseColorValue == baseColorValue) {
        _queueX[queueTail] = 0;
        _queueY[queueTail] = y;
        queueTail++;
        _setVisited(0, y);
      }
    }

    if (queueTail == 0) return false;

    bool reachedRight = false;

    // BFS - 4 directions
    const dx = [1, -1, 0, 0];
    const dy = [0, 0, 1, -1];

    while (queueHead < queueTail) {
      final cx = _queueX[queueHead];
      final cy = _queueY[queueHead];
      queueHead++;

      _connectedCellsX.add(cx);
      _connectedCellsY.add(cy);

      if (cx == width - 1) {
        reachedRight = true;
      }

      for (int i = 0; i < 4; i++) {
        final nx = cx + dx[i];
        final ny = cy + dy[i];

        if (nx < 0 || nx >= width || ny < 0 || ny >= height) continue;
        if (_isVisited(nx, ny)) continue;

        final cell = grid[ny][nx];
        if (cell.type != CellType.empty && cell.baseColorValue == baseColorValue) {
          _setVisited(nx, ny);
          _queueX[queueTail] = nx;
          _queueY[queueTail] = ny;
          queueTail++;
        }
      }
    }

    if (!reachedRight) {
      _connectedCellsX.clear();
      _connectedCellsY.clear();
    }

    return reachedRight;
  }

  @pragma('vm:prefer-inline')
  bool _isVisited(int x, int y) {
    final idx = y * gridSystem.width + x;
    return (_visitedBitmap[idx >> 5] & (1 << (idx & 31))) != 0;
  }

  @pragma('vm:prefer-inline')
  void _setVisited(int x, int y) {
    final idx = y * gridSystem.width + x;
    _visitedBitmap[idx >> 5] |= (1 << (idx & 31));
  }
}
