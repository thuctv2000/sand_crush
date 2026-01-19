import 'package:flutter/material.dart';
import '../../core/constants/theme_constants.dart';

/// Widget to display the current score
class ScoreDisplay extends StatelessWidget {
  final int score;

  const ScoreDisplay({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ThemeConstants.scoreHeight,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: ThemeConstants.frameDark,
        borderRadius: BorderRadius.circular(ThemeConstants.frameRadius),
        border: Border.all(
          color: ThemeConstants.woodDark,
          width: 3,
        ),
      ),
      child: Center(
        child: Text(
          '$score',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
