import 'package:flutter/material.dart';

/// Central place for MindCabinet's visual theme.
///
/// To restyle the whole app, change [seedColor] (and optionally the surface
/// tints below). Everything else derives from Material 3's ColorScheme.
class AppTheme {
  /// Wood-tone seed color. Change this single value to recolor the app.
  static const Color seedColor = Color(0xFFBA8C63);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
