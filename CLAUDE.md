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

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # MaterialApp configuration
│
├── core/
│   ├── constants/
│   │   ├── game_constants.dart  # Grid size, tick rate, physics params
│   │   └── theme_constants.dart # Colors, dimensions, styling
│   └── utils/
│       └── color_utils.dart     # Color conversion helpers
│
├── models/
│   ├── cell.dart                # Cell data model with CellType enum
│   ├── tetromino.dart           # Tetromino shape definitions
│   └── game_state.dart          # Game state (score, level, status)
│
├── game/
│   ├── sand_game.dart           # Main FlameGame class
│   ├── systems/
│   │   ├── grid_system.dart     # Grid data management
│   │   ├── physics_system.dart  # Sand physics simulation
│   │   └── clear_system.dart    # Line clearing + BFS + animation
│   └── components/
│       ├── grid_renderer.dart   # Grid rendering
│       ├── draggable_block.dart # Draggable tetromino block
│       └── block_tray.dart      # Block tray at bottom
│
├── services/
│   ├── audio_service.dart       # Audio management singleton
│   └── game_service.dart        # Game logic coordination
│
└── ui/
    ├── screens/
    │   └── game_screen.dart     # Main game screen
    └── widgets/
        ├── score_display.dart   # Score display widget
        └── game_frame.dart      # Wooden frame container
```

## Architecture

### Core Layer
- **GameConstants** - All game configuration (grid size, tick rate, physics params)
- **ThemeConstants** - Visual styling (colors, dimensions)
- **ColorUtils** - Color conversion utilities

### Models Layer
- **Cell** - Grid cell with type, color, and scale for animation
- **Tetromino** - Shape definitions (I, O, T, L, J, S, Z) with colors
- **GameState** - Score, level, game status tracking

### Game Layer
- **SandGame** - Main FlameGame class, coordinates systems
- **GridSystem** - Grid data storage and queries
- **PhysicsSystem** - Sand falling physics (3 iterations/frame)
- **ClearSystem** - BFS line clearing with sweep animation

### Components Layer
- **GridRenderer** - Batch renders cells grouped by color
- **DraggableBlock** - Handles drag interactions and placement
- **BlockTray** - Holds 3 blocks, auto-refills when empty

### Services Layer
- **AudioService** - Singleton for sound effects
- **GameService** - Game state coordination

### UI Layer
- **GameScreen** - Main screen layout
- **ScoreDisplay** - Score widget
- **GameFrame** - Wooden frame container

## Key Technical Details

### Color Handling (Flutter 3.x)
Colors in Flutter 3.x have `a`, `r`, `g`, `b` as doubles (0.0-1.0). Use ColorUtils:
```dart
int value = ColorUtils.colorToInt(color);
Color color = ColorUtils.intToColor(value);
Color darker = ColorUtils.darkenColor(color, 0.7);
```

### Clear Logic Flow
1. `PhysicsSystem.isSandSettled` - no movement for 10 frames
2. `ClearSystem.checkLines()` - BFS from left edge
3. Find all connected same-color cells reaching right edge
4. Sort by X for left-to-right sweep animation
5. Clear in batches with shrink animation

### Performance Optimizations
- Bitmap-based visited tracking for BFS (`Int32List`)
- Pre-allocated BFS buffers (`_queueX`, `_queueY`)
- Color grouping in renderer for batch drawing
- Physics runs multiple iterations per frame

### Game Configuration
All constants are centralized in `core/constants/`:
- Grid: 100x160 cells
- Tick rate: 0.016s (~60fps)
- Block scale: 8 (each tetromino cell = 8x8 sand particles)
- Physics iterations: 3 per frame
- Settle threshold: 10 frames

## Dependencies

- **flame** (^1.30.1) - Game engine
- **flame_audio** (^2.10.6) - Audio playback
- **flutter_lints** - Code analysis
