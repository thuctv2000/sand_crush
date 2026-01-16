import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/sand_game.dart';
import 'audio/audio_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hide status bar for fullscreen experience
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Initialize audio
  await AudioManager().init();

  runApp(const SandCrushApp());
}

class SandCrushApp extends StatelessWidget {
  const SandCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  // Wood colors
  static const Color woodLight = Color(0xFFD4A574);
  static const Color woodMedium = Color(0xFFB8956E);
  static const Color woodDark = Color(0xFF8B6914);
  static const Color frameDark = Color(0xFF5D4E37);
  static const Color gameAreaBg = Color(0xFF2D1810);
  static const Color trayBg = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [woodLight, woodMedium],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // Score area (placeholder)
                Container(
                  height: 60,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: frameDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: woodDark, width: 3),
                  ),
                  child: const Center(
                    child: Text(
                      '0',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // Game area with wooden frame
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: frameDark,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: woodDark, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: gameAreaBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: GameWidget<SandGame>.controlled(
                          gameFactory: SandGame.new,
                        ),
                      ),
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
