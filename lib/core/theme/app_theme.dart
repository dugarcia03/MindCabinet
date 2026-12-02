import 'package:flutter/material.dart';
import 'package:mind_cabinet/core/settings/app_settings.dart';

/// Builds MindCabinet's light/dark themes from user-chosen seed colors,
/// font scale and visual density.
///
/// The default seed is the wood tone `#BA8C63` (see [kDefaultLightSeed]).
/// Everything else derives from Material 3's ColorScheme.
class AppTheme {
  static ThemeData light(
    Color seed, {
    double textScale = 1.0,
    VisualDensity density = VisualDensity.standard,
  }) =>
      _base(
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        textScale,
        density,
      );

  static ThemeData dark(
    Color seed, {
    double textScale = 1.0,
    VisualDensity density = VisualDensity.standard,
  }) =>
      _base(
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        textScale,
        density,
      );

  static ThemeData _base(
    ColorScheme scheme,
    double textScale,
    VisualDensity density,
  ) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      visualDensity: density,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
    // Scale the text theme by the chosen font-size factor.
    if (textScale == 1.0) return base;
    return base.copyWith(
      textTheme: base.textTheme.apply(fontSizeFactor: textScale),
    );
  }
}
