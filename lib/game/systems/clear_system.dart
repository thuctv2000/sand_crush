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
  late final Int32List _visitedFromLeft;
  late final Int32List _visitedFromRight;
  late final Int32List _queueX;
  late final Int32List _queueY;

  // Callback for when lines are cleared
  void Function(int cellsCleared)? onLinesCleared;

  ClearSystem({required this.gridSystem}) {
    final totalCells = gridSystem.width * gridSystem.height;
    _visitedFromLeft = Int32List((totalCells + 31) >> 5);
    _visitedFromRight = Int32List((totalCells + 31) >> 5);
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

    final grid = gridSystem.grid;

    // Playable bounds
    final left = gridSystem.playableLeft;
    final top = gridSystem.playableTop;
    final bottom = gridSystem.playableBottom;

    // Collect unique BASE colors on left edge of playable area
    final leftEdgeColors = <int>{};
    for (int y = top; y < bottom; y++) {
      final cell = grid[y][left];
      if (cell.type != CellType.empty) {
        leftEdgeColors.add(cell.baseColorValue);
      }
    }

    // Check each color for left-to-right connection within playable area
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
    final grid = gridSystem.grid;

    // Playable bounds
    final left = gridSystem.playableLeft;
    final right = gridSystem.playableRight;
    final top = gridSystem.playableTop;
    final bottom = gridSystem.playableBottom;

    // Clear visited bitmaps
    _visitedFromLeft.fillRange(0, _visitedFromLeft.length, 0);
    _visitedFromRight.fillRange(0, _visitedFromRight.length, 0);
    _connectedCellsX.clear();
    _connectedCellsY.clear();

    // BFS - 4 directions
    const dx = [1, -1, 0, 0];
    const dy = [0, 0, 1, -1];

    // Step 1: BFS from left edge
    int queueHead = 0;
    int queueTail = 0;

    for (int y = top; y < bottom; y++) {
      final cell = grid[y][left];
      if (cell.type != CellType.empty && cell.baseColorValue == baseColorValue) {
        _queueX[queueTail] = left;
        _queueY[queueTail] = y;
        queueTail++;
        _setVisitedLeft(left, y);
      }
    }

    if (queueTail == 0) return false;

    bool reachedRight = false;

    while (queueHead < queueTail) {
      final cx = _queueX[queueHead];
      final cy = _queueY[queueHead];
      queueHead++;

      if (cx == right - 1) {
        reachedRight = true;
      }

      for (int i = 0; i < 4; i++) {
        final nx = cx + dx[i];
        final ny = cy + dy[i];

        if (nx < left || nx >= right || ny < top || ny >= bottom) continue;
        if (_isVisitedLeft(nx, ny)) continue;

        final cell = grid[ny][nx];
        if (cell.type != CellType.empty && cell.baseColorValue == baseColorValue) {
          _setVisitedLeft(nx, ny);
          _queueX[queueTail] = nx;
          _queueY[queueTail] = ny;
          queueTail++;
        }
      }
    }

    if (!reachedRight) return false;

    // Step 2: BFS from right edge
    queueHead = 0;
    queueTail = 0;

    for (int y = top; y < bottom; y++) {
      final cell = grid[y][right - 1];
      if (cell.type != CellType.empty && cell.baseColorValue == baseColorValue) {
        _queueX[queueTail] = right - 1;
        _queueY[queueTail] = y;
        queueTail++;
        _setVisitedRight(right - 1, y);
      }
    }

    while (queueHead < queueTail) {
      final cx = _queueX[queueHead];
      final cy = _queueY[queueHead];
      queueHead++;

      for (int i = 0; i < 4; i++) {
        final nx = cx + dx[i];
        final ny = cy + dy[i];

        if (nx < left || nx >= right || ny < top || ny >= bottom) continue;
        if (_isVisitedRight(nx, ny)) continue;

        final cell = grid[ny][nx];
        if (cell.type != CellType.empty && cell.baseColorValue == baseColorValue) {
          _setVisitedRight(nx, ny);
          _queueX[queueTail] = nx;
          _queueY[queueTail] = ny;
          queueTail++;
        }
      }
    }

    // Step 3: Collect cells that are reachable from BOTH left and right
    for (int y = top; y < bottom; y++) {
      for (int x = left; x < right; x++) {
        if (_isVisitedLeft(x, y) && _isVisitedRight(x, y)) {
          _connectedCellsX.add(x);
          _connectedCellsY.add(y);
        }
      }
    }

    return _connectedCellsX.isNotEmpty;
  }

  @pragma('vm:prefer-inline')
  bool _isVisitedLeft(int x, int y) {
    final idx = y * gridSystem.width + x;
    return (_visitedFromLeft[idx >> 5] & (1 << (idx & 31))) != 0;
  }

  @pragma('vm:prefer-inline')
  void _setVisitedLeft(int x, int y) {
    final idx = y * gridSystem.width + x;
    _visitedFromLeft[idx >> 5] |= (1 << (idx & 31));
  }

  @pragma('vm:prefer-inline')
  bool _isVisitedRight(int x, int y) {
    final idx = y * gridSystem.width + x;
    return (_visitedFromRight[idx >> 5] & (1 << (idx & 31))) != 0;
  }

  @pragma('vm:prefer-inline')
  void _setVisitedRight(int x, int y) {
    final idx = y * gridSystem.width + x;
    _visitedFromRight[idx >> 5] |= (1 << (idx & 31));
  }
}
