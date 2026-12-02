import 'package:flutter/material.dart';
import 'package:mind_cabinet/core/settings/app_settings.dart';

/// Builds MindCabinet's light/dark themes from user-chosen seed colors.
///
/// The default seed is the wood tone `#BA8C63` (see [kDefaultLightSeed]).
/// Everything else derives from Material 3's ColorScheme.
class AppTheme {
  static ThemeData light(Color seed) =>
      _base(ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light));

  static ThemeData dark(Color seed) =>
      _base(ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark));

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
