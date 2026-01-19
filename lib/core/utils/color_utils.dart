import 'dart:ui';

/// Utility functions for color manipulation
abstract class ColorUtils {
  /// Convert Color to int value for efficient storage
  static int colorToInt(Color c) {
    final a = (c.a * 255).round();
    final r = (c.r * 255).round();
    final g = (c.g * 255).round();
    final b = (c.b * 255).round();
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  /// Convert int value back to Color
  static Color intToColor(int value) {
    return Color(value);
  }

  /// Darken a color by a factor (0.0 - 1.0)
  /// factor = 0.7 means 70% of original brightness
  static Color darkenColor(Color c, double factor) {
    return Color.fromARGB(
      255,
      (c.r * 255 * factor).round(),
      (c.g * 255 * factor).round(),
      (c.b * 255 * factor).round(),
    );
  }

  /// Lighten a color by a factor
  static Color lightenColor(Color c, double factor) {
    final r = (c.r * 255).round();
    final g = (c.g * 255).round();
    final b = (c.b * 255).round();
    return Color.fromARGB(
      255,
      (r + (255 - r) * factor).round().clamp(0, 255),
      (g + (255 - g) * factor).round().clamp(0, 255),
      (b + (255 - b) * factor).round().clamp(0, 255),
    );
  }
}
