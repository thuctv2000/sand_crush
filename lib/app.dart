import 'package:flutter/material.dart';
import 'ui/screens/game_screen.dart';

/// Main application widget
class SandCrushApp extends StatelessWidget {
  const SandCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sand Crush',
      home: GameScreen(),
    );
  }
}
