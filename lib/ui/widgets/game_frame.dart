import 'package:flutter/material.dart';
import '../../core/constants/theme_constants.dart';

/// Wooden frame container for the game area
class GameFrame extends StatelessWidget {
  final Widget child;

  const GameFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeConstants.frameDark,
        borderRadius: BorderRadius.circular(ThemeConstants.frameRadius),
        border: Border.all(
          color: ThemeConstants.woodDark,
          width: ThemeConstants.frameBorderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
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
            color: ThemeConstants.gameAreaBg,
            borderRadius: BorderRadius.circular(4),
          ),
          child: child,
        ),
      ),
    );
  }
}
