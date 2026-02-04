import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../core/constants/theme_constants.dart';
import '../../game/sand_game.dart';
import '../widgets/score_display.dart';
import '../widgets/game_frame.dart';

/// Main game screen
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  void _openSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ThemeConstants.woodMedium,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ThemeConstants.woodDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            // Sound toggle
            ListTile(
              leading: const Icon(Icons.volume_up, color: Colors.white),
              title: const Text(
                'Sound',
                style: TextStyle(color: Colors.white),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  // TODO: Implement sound toggle
                },
                activeColor: ThemeConstants.woodLight,
              ),
            ),
            // Music toggle
            ListTile(
              leading: const Icon(Icons.music_note, color: Colors.white),
              title: const Text(
                'Music',
                style: TextStyle(color: Colors.white),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {
                  // TODO: Implement music toggle
                },
                activeColor: ThemeConstants.woodLight,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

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
                // Top bar with score and settings
                Row(
                  children: [
                    // Score display
                    const Expanded(
                      child: ScoreDisplay(score: 0),
                    ),
                    // Settings button
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _openSettings(context),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: ThemeConstants.frameDark,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: ThemeConstants.woodDark,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.settings,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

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
