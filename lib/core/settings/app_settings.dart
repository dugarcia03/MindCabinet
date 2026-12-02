import 'package:flutter/material.dart';

/// How items are displayed in the content area.
enum ViewMode { grid, list }

/// How the content list is ordered.
enum SortMode {
  nameAsc,
  nameDesc,
  createdNewest,
  createdOldest,
}

extension SortModeLabel on SortMode {
  String get label {
    switch (this) {
      case SortMode.nameAsc:
        return 'Nombre (A-Z)';
      case SortMode.nameDesc:
        return 'Nombre (Z-A)';
      case SortMode.createdNewest:
        return 'Más recientes';
      case SortMode.createdOldest:
        return 'Más antiguos';
    }
  }
}

/// Default wood-tone seed colors (used when the user hasn't picked one).
const Color kDefaultLightSeed = Color(0xFFBA8C63);
const Color kDefaultDarkSeed = Color(0xFFBA8C63);

/// Immutable bag of user preferences (persisted in Hive).
class AppSettings {
  final ViewMode viewMode;

  /// Light / dark / follow the OS setting.
  final ThemeMode themeMode;

  /// Seed color used to generate the light theme.
  final Color lightSeed;

  /// Seed color used to generate the dark theme.
  final Color darkSeed;

  const AppSettings({
    this.viewMode = ViewMode.grid,
    this.themeMode = ThemeMode.system,
    this.lightSeed = kDefaultLightSeed,
    this.darkSeed = kDefaultDarkSeed,
  });

  AppSettings copyWith({
    ViewMode? viewMode,
    ThemeMode? themeMode,
    Color? lightSeed,
    Color? darkSeed,
  }) {
    return AppSettings(
      viewMode: viewMode ?? this.viewMode,
      themeMode: themeMode ?? this.themeMode,
      lightSeed: lightSeed ?? this.lightSeed,
      darkSeed: darkSeed ?? this.darkSeed,
    );
  }
}
