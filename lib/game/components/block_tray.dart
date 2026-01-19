import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../../models/tetromino.dart';
import '../../core/constants/game_constants.dart';
import '../../core/constants/theme_constants.dart';
import '../sand_game.dart';
import 'draggable_block.dart';

/// Tray that holds draggable blocks at the bottom of the screen
class BlockTray extends PositionComponent with HasGameReference<SandGame> {
  final Random _random = Random();
  final List<DraggableBlock?> slots = [null, null, null];

  @override
  Future<void> onLoad() async {
    super.onLoad();
    size = Vector2(game.size.x, ThemeConstants.trayHeight);
    position = Vector2(0, game.size.y - size.y);

    refill();
  }

  /// Refill empty slots with new blocks
  void refill() {
    for (int i = 0; i < 3; i++) {
      if (slots[i] == null) {
        _spawnBlock(i);
      }
    }
  }

  void _spawnBlock(int slotIndex) {
    final shape = Tetromino.allShapes[_random.nextInt(Tetromino.allShapes.length)];

    final block = DraggableBlock(
      tetromino: shape,
      gridSystem: game.gridSystem,
      blockScale: GameConstants.blockScale,
      onPlace: () {
        slots[slotIndex] = null;
        _checkRefill();
      },
      onReturn: () {
        // Just visual return
      },
    );

    add(block);
    slots[slotIndex] = block;

    double slotWidth = size.x / 3;
    block.position = Vector2(slotWidth * slotIndex, ThemeConstants.traySlotSpacing);
  }

  void _checkRefill() {
    if (slots.every((b) => b == null)) {
      refill();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      size.toRect(),
      Paint()..color = ThemeConstants.trayBg.withValues(alpha: 0.2),
    );
  }
}
