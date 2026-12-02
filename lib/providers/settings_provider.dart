import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:mind_cabinet/core/settings/app_settings.dart';

/// Settings persisted in a tiny Hive box so preferences survive restarts.
class SettingsNotifier extends Notifier<AppSettings> {
  static const String boxName = 'settings';
  static const String _viewModeKey = 'viewMode';
  static const String _themeModeKey = 'themeMode';
  static const String _lightSeedKey = 'lightSeed';
  static const String _darkSeedKey = 'darkSeed';

  Box get _box => Hive.box(boxName);

  @override
  AppSettings build() {
    final storedView = _box.get(_viewModeKey) as String?;
    final viewMode = ViewMode.values.firstWhere(
      (m) => m.name == storedView,
      orElse: () => ViewMode.grid,
    );

    final storedTheme = _box.get(_themeModeKey) as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == storedTheme,
      orElse: () => ThemeMode.system,
    );

    final lightSeedValue = _box.get(_lightSeedKey) as int?;
    final darkSeedValue = _box.get(_darkSeedKey) as int?;

    return AppSettings(
      viewMode: viewMode,
      themeMode: themeMode,
      lightSeed:
          lightSeedValue != null ? Color(lightSeedValue) : kDefaultLightSeed,
      darkSeed:
          darkSeedValue != null ? Color(darkSeedValue) : kDefaultDarkSeed,
    );
  }

  void setViewMode(ViewMode mode) {
    _box.put(_viewModeKey, mode.name);
    state = state.copyWith(viewMode: mode);
  }

  void setThemeMode(ThemeMode mode) {
    _box.put(_themeModeKey, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  /// Convenience toggle used by the sidebar button: cycles light <-> dark.
  /// If currently following the system, switches to the opposite of what is
  /// shown so the first tap always produces a visible change.
  void toggleLightDark(Brightness currentBrightness) {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    setThemeMode(next);
  }

  void setLightSeed(Color color) {
    _box.put(_lightSeedKey, _argb(color));
    state = state.copyWith(lightSeed: color);
  }

  void setDarkSeed(Color color) {
    _box.put(_darkSeedKey, _argb(color));
    state = state.copyWith(darkSeed: color);
  }

  void resetSeeds() {
    _box.put(_lightSeedKey, _argb(kDefaultLightSeed));
    _box.put(_darkSeedKey, _argb(kDefaultDarkSeed));
    state = state.copyWith(
      lightSeed: kDefaultLightSeed,
      darkSeed: kDefaultDarkSeed,
    );
  }

  /// Convert a Color to a stored ARGB int without the deprecated `.value`.
  int _argb(Color c) {
    int ch(double v) => (v * 255.0).round() & 0xff;
    return (ch(c.a) << 24) | (ch(c.r) << 16) | (ch(c.g) << 8) | ch(c.b);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
