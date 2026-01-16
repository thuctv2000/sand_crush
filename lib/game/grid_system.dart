import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import '../audio/audio_manager.dart';

enum CellType { empty, sand, solid }

class Cell {
  CellType type;
  int colorValue; // Actual display color (may be darker)
  int baseColorValue; // Base color for matching in BFS
  double scale;

  Cell({this.type = CellType.empty, this.colorValue = 0x00000000, this.baseColorValue = 0x00000000, this.scale = 1.0});

  Color get color => Color(colorValue);

  /// Set display color only
  set color(Color c) {
    final a = (c.a * 255).round();
    final r = (c.r * 255).round();
    final g = (c.g * 255).round();
    final b = (c.b * 255).round();
    colorValue = (a << 24) | (r << 16) | (g << 8) | b;
  }

  /// Set base color (used for BFS matching)
  void setBaseColor(Color c) {
    final a = (c.a * 255).round();
    final r = (c.r * 255).round();
    final g = (c.g * 255).round();
    final b = (c.b * 255).round();
    baseColorValue = (a << 24) | (r << 16) | (g << 8) | b;
  }
}

class GridSystem {
  final int width;
  final int height;
  late List<List<Cell>> grid;
  final Random _random = Random();
  final AudioManager _audio = AudioManager();

  // Clearing state
  final List<int> _clearingCellsX = []; // Cells currently being animated (shrinking)
  final List<int> _clearingCellsY = [];
  final List<int> _connectedCellsX = []; // All connected cells to clear (from BFS)
  final List<int> _connectedCellsY = [];
  int _connectedIndex = 0; // Current position in connected cells list
  static const double _shrinkSpeed = 0.5; // Very fast shrink for instant disappear
  static const int _columnsPerBatch = 3; // Fewer columns for sequential wave effect

  // Settling state - track if sand is still moving
  bool _sandMoved = false;
  int _settleFrames = 0; // Count frames without movement
  static const int _settleThreshold = 10; // Frames to wait before checking lines

  // Reusable buffers for BFS (avoid allocation each frame)
  late final Int32List _visitedBitmap; // Bitmap for O(1) visited check
  late final Int32List _queueX;
  late final Int32List _queueY;

  GridSystem({required this.width, required this.height}) {
    grid = List.generate(
      height,
      (y) => List.generate(width, (x) => Cell()),
    );
    // Pre-allocate BFS buffers
    final totalCells = width * height;
    _visitedBitmap = Int32List((totalCells + 31) >> 5); // Bitmap: 1 bit per cell
    _queueX = Int32List(totalCells);
    _queueY = Int32List(totalCells);
  }

  void update(double dt) {
    // 1. Process Clearing (Sweep from left to right with shrink animation)
    if (_clearingCellsX.isNotEmpty || _connectedCellsX.isNotEmpty) {
      _processClearingAnimation();
    }

    // 2. Process Physics (Bottom to Top) - only if not clearing
    if (_clearingCellsX.isEmpty && _connectedCellsX.isEmpty) {
      _processPhysics();
    }
  }

  void _processClearingAnimation() {
    int writeIdx = 0;
    double minScale = 1.0;

    // Animate currently clearing cells
    for (int i = 0; i < _clearingCellsX.length; i++) {
      final x = _clearingCellsX[i];
      final y = _clearingCellsY[i];
      final cell = grid[y][x];

      if (cell.type != CellType.empty && cell.scale > 0) {
        cell.scale -= _shrinkSpeed;
        if (cell.scale <= 0) {
          cell.scale = 1.0;
          cell.type = CellType.empty;
          cell.colorValue = 0x00000000;
        } else {
          // Keep this cell in the list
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

    // Add next batch when current batch is mostly shrunk (continuous wave effect)
    // Start next batch when cells are 50% shrunk for overlapping wave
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
      _connectedCellsX.clear();
      _connectedCellsY.clear();
      _connectedIndex = 0;
      return;
    }

    // Find the next few columns worth of cells
    // Connected cells are sorted by x, so we find all cells in the next N columns
    int startX = _connectedCellsX[_connectedIndex];
    int maxX = startX + _columnsPerBatch;

    while (_connectedIndex < _connectedCellsX.length &&
        _connectedCellsX[_connectedIndex] < maxX) {
      _clearingCellsX.add(_connectedCellsX[_connectedIndex]);
      _clearingCellsY.add(_connectedCellsY[_connectedIndex]);
      _connectedIndex++;
    }
  }

  void _processPhysics() {
    _sandMoved = false;

    // Run physics multiple times per frame for faster falling
    for (int iteration = 0; iteration < 3; iteration++) {
      for (int y = height - 2; y >= 0; y--) {
        final row = grid[y];
        final rowBelow = grid[y + 1];

        for (int x = 0; x < width; x++) {
          if (row[x].type == CellType.sand) {
            _updateSandParticle(x, y, row, rowBelow);
          }
        }
      }
    }

    // Track settling
    if (_sandMoved) {
      _settleFrames = 0;
    } else {
      _settleFrames++;
    }
  }

  /// Returns true if sand has settled (not moving for a while)
  bool get isSandSettled => _settleFrames >= _settleThreshold;

  void _updateSandParticle(int x, int y, List<Cell> row, List<Cell> rowBelow) {
    // 1. Try to move down
    if (rowBelow[x].type == CellType.empty) {
      _swapCells(row[x], rowBelow[x]);
      return;
    }

    // 2. Try to move down-left or down-right
    final canMoveLeft = x > 0 && rowBelow[x - 1].type == CellType.empty;
    final canMoveRight = x < width - 1 && rowBelow[x + 1].type == CellType.empty;

    if (canMoveLeft && canMoveRight) {
      _swapCells(row[x], rowBelow[_random.nextBool() ? x - 1 : x + 1]);
    } else if (canMoveLeft) {
      _swapCells(row[x], rowBelow[x - 1]);
    } else if (canMoveRight) {
      _swapCells(row[x], rowBelow[x + 1]);
    }
  }

  @pragma('vm:prefer-inline')
  void _swapCells(Cell from, Cell to) {
    to.type = from.type;
    to.colorValue = from.colorValue;
    to.baseColorValue = from.baseColorValue;
    from.type = CellType.empty;
    from.colorValue = 0x00000000;
    from.baseColorValue = 0x00000000;
    _sandMoved = true; // Mark that sand moved this frame
  }

  void checkLines() {
    if (_clearingCellsX.isNotEmpty || _connectedCellsX.isNotEmpty) return;

    // Collect unique BASE colors on left edge (ignore dark variations)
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
        // Sort connected cells by x coordinate for left-to-right sweep
        _sortConnectedCellsByX();
        _connectedIndex = 0;
        _addNextClearingBatch();
        _audio.playLineClear();
        return;
      }
    }
  }

  /// Sort connected cells by x coordinate for left-to-right sweep animation
  void _sortConnectedCellsByX() {
    // Simple insertion sort (good for mostly sorted or small arrays)
    // We need to sort both X and Y arrays together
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

  /// BFS to find all cells of given BASE color that connect left edge to right edge
  /// Returns true if connection exists, and populates _connectedCells lists
  bool _findConnectedCells(int baseColorValue) {
    // Clear visited bitmap
    _visitedBitmap.fillRange(0, _visitedBitmap.length, 0);
    _connectedCellsX.clear();
    _connectedCellsY.clear();

    int queueHead = 0;
    int queueTail = 0;

    // Add starting points on left edge (match by BASE color)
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

      // Add to connected cells list
      _connectedCellsX.add(cx);
      _connectedCellsY.add(cy);

      // Check if reached right edge
      if (cx == width - 1) {
        reachedRight = true;
      }

      // Check 4 neighbors
      for (int i = 0; i < 4; i++) {
        final nx = cx + dx[i];
        final ny = cy + dy[i];

        // Bounds check
        if (nx < 0 || nx >= width || ny < 0 || ny >= height) continue;

        // Skip if visited
        if (_isVisited(nx, ny)) continue;

        // Check if same BASE color (ignores dark variations)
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
      // No connection, clear the lists
      _connectedCellsX.clear();
      _connectedCellsY.clear();
    }

    return reachedRight;
  }

  @pragma('vm:prefer-inline')
  bool _isVisited(int x, int y) {
    final idx = y * width + x;
    return (_visitedBitmap[idx >> 5] & (1 << (idx & 31))) != 0;
  }

  @pragma('vm:prefer-inline')
  void _setVisited(int x, int y) {
    final idx = y * width + x;
    _visitedBitmap[idx >> 5] |= (1 << (idx & 31));
  }
}
