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
  static const String _fontSizeKey = 'fontSize';
  static const String _densityKey = 'density';
  static const String _defaultSortKey = 'defaultSort';
  static const String _confirmOpenKey = 'confirmBeforeOpenLink';
  static const String _linkActionKey = 'linkAction';
  static const String _rememberWindowKey = 'rememberWindow';
  static const String _startOnLastKey = 'startOnLastSection';
  static const String _confirmDeleteKey = 'confirmBeforeDelete';
  // Stored window bounds + last section (not toggles, just persisted state).
  static const String _windowBoundsKey = 'windowBounds'; // "x,y,w,h"
  static const String _lastSectionKey = 'lastSection'; // typeId or '' = Library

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

    final storedFont = _box.get(_fontSizeKey) as String?;
    final fontSize = FontSize.values.firstWhere(
      (f) => f.name == storedFont,
      orElse: () => FontSize.medium,
    );

    final storedDensity = _box.get(_densityKey) as String?;
    final density = DisplayDensity.values.firstWhere(
      (d) => d.name == storedDensity,
      orElse: () => DisplayDensity.standard,
    );

    final storedSort = _box.get(_defaultSortKey) as String?;
    final defaultSort = SortMode.values.firstWhere(
      (s) => s.name == storedSort,
      orElse: () => SortMode.nameAsc,
    );

    final confirmOpen = _box.get(_confirmOpenKey) as bool? ?? false;

    final storedLinkAction = _box.get(_linkActionKey) as String?;
    final linkAction = LinkAction.values.firstWhere(
      (a) => a.name == storedLinkAction,
      orElse: () => LinkAction.open,
    );

    final rememberWindow = _box.get(_rememberWindowKey) as bool? ?? true;
    final startOnLast = _box.get(_startOnLastKey) as bool? ?? false;
    final confirmDelete = _box.get(_confirmDeleteKey) as bool? ?? true;

    return AppSettings(
      viewMode: viewMode,
      themeMode: themeMode,
      lightSeed:
          lightSeedValue != null ? Color(lightSeedValue) : kDefaultLightSeed,
      darkSeed:
          darkSeedValue != null ? Color(darkSeedValue) : kDefaultDarkSeed,
      fontSize: fontSize,
      density: density,
      defaultSort: defaultSort,
      confirmBeforeOpenLink: confirmOpen,
      linkAction: linkAction,
      rememberWindow: rememberWindow,
      startOnLastSection: startOnLast,
      confirmBeforeDelete: confirmDelete,
    );
  }

  // ---- Window bounds & last section (plain persisted state) ----

  /// Stored window bounds as [x, y, width, height], or null if none.
  List<double>? get windowBounds {
    final raw = _box.get(_windowBoundsKey) as String?;
    if (raw == null) return null;
    final parts = raw.split(',');
    if (parts.length != 4) return null;
    final nums = parts.map(double.tryParse).toList();
    if (nums.any((n) => n == null)) return null;
    return nums.cast<double>();
  }

  void saveWindowBounds(double x, double y, double w, double h) {
    _box.put(_windowBoundsKey, '$x,$y,$w,$h');
  }

  /// Last visited section: a typeId, or '' meaning Library. Null if never set.
  String? get lastSection => _box.get(_lastSectionKey) as String?;

  void saveLastSection(String? typeId) {
    _box.put(_lastSectionKey, typeId ?? '');
  }

  void setViewMode(ViewMode mode) {
    _box.put(_viewModeKey, mode.name);
    state = state.copyWith(viewMode: mode);
  }

  void setFontSize(FontSize size) {
    _box.put(_fontSizeKey, size.name);
    state = state.copyWith(fontSize: size);
  }

  void setDensity(DisplayDensity density) {
    _box.put(_densityKey, density.name);
    state = state.copyWith(density: density);
  }

  void setDefaultSort(SortMode sort) {
    _box.put(_defaultSortKey, sort.name);
    state = state.copyWith(defaultSort: sort);
  }

  void setConfirmBeforeOpenLink(bool value) {
    _box.put(_confirmOpenKey, value);
    state = state.copyWith(confirmBeforeOpenLink: value);
  }

  void setLinkAction(LinkAction action) {
    _box.put(_linkActionKey, action.name);
    state = state.copyWith(linkAction: action);
  }

  void setRememberWindow(bool value) {
    _box.put(_rememberWindowKey, value);
    state = state.copyWith(rememberWindow: value);
  }

  void setStartOnLastSection(bool value) {
    _box.put(_startOnLastKey, value);
    state = state.copyWith(startOnLastSection: value);
  }

  void setConfirmBeforeDelete(bool value) {
    _box.put(_confirmDeleteKey, value);
    state = state.copyWith(confirmBeforeDelete: value);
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
