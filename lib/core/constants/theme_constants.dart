import 'dart:ui';

/// Theme and visual constants
abstract class ThemeConstants {
  // Game background
  static const Color backgroundColor = Color(0xFF2D1810);

  // Wood frame colors
  static const Color woodLight = Color(0xFFD4A574);
  static const Color woodMedium = Color(0xFFB8956E);
  static const Color woodDark = Color(0xFF8B6914);
  static const Color frameDark = Color(0xFF5D4E37);

  // Game area
  static const Color gameAreaBg = Color(0xFF2D1810);
  static const Color trayBg = Color(0xFF1A1A1A);

  // Grid rendering
  static const double cellGap = 0.3; // Gap between cells

  // UI dimensions
  static const double framePadding = 12.0;
  static const double frameRadius = 8.0;
  static const double frameBorderWidth = 4.0;
  static const double scoreHeight = 60.0;

  // Block tray
  static const double trayHeight = 150.0;
  static const double traySlotSpacing = 20.0;
}
