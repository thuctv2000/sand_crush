# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Sand Crush is a Flutter game built with the Flame game engine. It combines falling-sand physics with Tetris-style block placement mechanics. Players drag tetromino-shaped blocks from a tray onto a grid where sand particles fall and settle according to physics simulation.

## Build and Development Commands

```bash
# Install dependencies
flutter pub get

# Run the app (debug mode)
flutter run

# Run on specific device
flutter run -d <device_id>

# Build release
flutter build apk          # Android
flutter build ios          # iOS
flutter build macos        # macOS

# Analyze code for issues
flutter analyze

# Run tests
flutter test
```

## Architecture

### Core Game Loop
- **SandGame** ([lib/game/sand_game.dart](lib/game/sand_game.dart)) - Main FlameGame class
  - Grid: 100x160 cells (smaller particles for better visuals)
  - Tick rate: 0.016s (~60fps physics)
  - Background color: `#1a1a2e` (dark blue)
  - Manages `GridSystem`, `GridRenderer`, and `BlockTray`

### Grid System
- **GridSystem** ([lib/game/grid_system.dart](lib/game/grid_system.dart)) - Core physics and clearing logic
  - **Cell types**: `empty`, `sand`, `solid`
  - **Color storage**: Uses `colorValue` (int) instead of Color object for performance
  - **Physics**: Runs 3 iterations per frame for faster falling
  - **Line clearing**: BFS algorithm to find same-colored particles connecting left to right edge
    - Only clears connected particles (not all same-colored)
    - Sweep animation from left to right with shrinking effect
    - `_columnsPerBatch = 3`, `_shrinkSpeed = 0.5`
  - **Settling detection**: Tracks `_settleFrames` - only checks lines when sand stops moving

### Block Mechanics
- **Tetromino** ([lib/game/tetromino_shapes.dart](lib/game/tetromino_shapes.dart)) - Shape definitions (I, O, T, L, J, S, Z) with colors
- **DraggableBlock** ([lib/game/draggable_block.dart](lib/game/draggable_block.dart))
  - Handles drag interactions and placement
  - `blockScale = 8` - each tetromino cell becomes 8x8 sand particles
  - Pre-computes `_darkParticles` pattern (20% darker particles for texture)
  - Cell gap: 0.3px for visual separation
- **BlockTray** ([lib/game/block_tray.dart](lib/game/block_tray.dart)) - Holds 3 draggable blocks, auto-refills when empty

### Rendering
- **GridRenderer** ([lib/components/grid_renderer.dart](lib/components/grid_renderer.dart))
  - Groups cells by color for batch rendering (performance optimization)
  - Cell gap: 0.3px between particles
  - Supports scale animation for clearing effect

### Audio
- **AudioManager** ([lib/audio/audio_manager.dart](lib/audio/audio_manager.dart)) - Singleton for sound effects
  - Safe loading with try-catch (won't crash if files missing)
  - Sound files in `assets/audio/`: `block_place.wav`, `block_drop.wav`, `line_clear.wav`, `line_clear_sweep.wav`

## Key Technical Details

### Color Handling (Flutter 3.x)
Colors in Flutter 3.x have `a`, `r`, `g`, `b` as doubles (0.0-1.0), not ints. Convert to int:
```dart
final a = (c.a * 255).round();
final r = (c.r * 255).round();
colorValue = (a << 24) | (r << 16) | (g << 8) | b;
```

### Clear Logic Flow
1. `checkLines()` called only when `isSandSettled` (no movement for 10 frames)
2. BFS from left edge cells, find all connected same-color cells
3. If path reaches right edge, store all connected cells in `_connectedCellsX/Y`
4. Sort by X for left-to-right sweep animation
5. Clear in batches with shrink animation

### Performance Optimizations
- Bitmap-based visited tracking for BFS (`Int32List`)
- Pre-allocated BFS buffers (`_queueX`, `_queueY`)
- Color grouping in renderer for batch drawing
- Physics runs multiple iterations per frame instead of higher tick rate

## Dependencies

- **flame** (^1.30.1) - Game engine
- **flame_audio** (^2.10.6) - Audio playback
- **flutter_lints** - Code analysis
