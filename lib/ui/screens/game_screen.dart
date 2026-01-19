import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../core/constants/theme_constants.dart';
import '../../game/sand_game.dart';
import '../widgets/score_display.dart';
import '../widgets/game_frame.dart';

/// Main game screen
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ThemeConstants.woodLight,
              ThemeConstants.woodMedium,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(ThemeConstants.framePadding),
            child: Column(
              children: [
                // Score display
                const ScoreDisplay(score: 0),

                // Game area with wooden frame
                Expanded(
                  child: GameFrame(
                    child: GameWidget<SandGame>.controlled(
                      gameFactory: SandGame.new,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
