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

/// Relative font size.
enum FontSize { small, medium, large }

extension FontSizeInfo on FontSize {
  String get label => switch (this) {
        FontSize.small => 'Pequeña',
        FontSize.medium => 'Mediana',
        FontSize.large => 'Grande',
      };

  double get scale => switch (this) {
        FontSize.small => 0.9,
        FontSize.medium => 1.0,
        FontSize.large => 1.15,
      };
}

/// What happens when the user clicks a related link.
enum LinkAction { open, copy }

extension LinkActionInfo on LinkAction {
  String get label => switch (this) {
        LinkAction.open => 'Abrir en el navegador',
        LinkAction.copy => 'Copiar al portapapeles',
      };
}

/// Visual density of list/controls.
enum DisplayDensity { compact, standard, comfortable }

extension DisplayDensityInfo on DisplayDensity {
  String get label => switch (this) {
        DisplayDensity.compact => 'Compacta',
        DisplayDensity.standard => 'Estándar',
        DisplayDensity.comfortable => 'Cómoda',
      };

  VisualDensity get visualDensity => switch (this) {
        DisplayDensity.compact => VisualDensity.compact,
        DisplayDensity.standard => VisualDensity.standard,
        DisplayDensity.comfortable => const VisualDensity(
            horizontal: 2,
            vertical: 2,
          ),
      };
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

  /// Relative font size.
  final FontSize fontSize;

  /// Visual density.
  final DisplayDensity density;

  /// Default sort order applied on first run / when reset.
  final SortMode defaultSort;

  /// Ask for confirmation before opening an external link.
  final bool confirmBeforeOpenLink;

  /// What a click on a link does (open vs copy).
  final LinkAction linkAction;

  /// Remember and restore window size/position across launches.
  final bool rememberWindow;

  /// Open on the last visited section instead of always starting on Library.
  final bool startOnLastSection;

  /// Ask for confirmation before deleting content.
  final bool confirmBeforeDelete;

  const AppSettings({
    this.viewMode = ViewMode.grid,
    this.themeMode = ThemeMode.system,
    this.lightSeed = kDefaultLightSeed,
    this.darkSeed = kDefaultDarkSeed,
    this.fontSize = FontSize.medium,
    this.density = DisplayDensity.standard,
    this.defaultSort = SortMode.nameAsc,
    this.confirmBeforeOpenLink = false,
    this.linkAction = LinkAction.open,
    this.rememberWindow = true,
    this.startOnLastSection = false,
    this.confirmBeforeDelete = true,
  });

  AppSettings copyWith({
    ViewMode? viewMode,
    ThemeMode? themeMode,
    Color? lightSeed,
    Color? darkSeed,
    FontSize? fontSize,
    DisplayDensity? density,
    SortMode? defaultSort,
    bool? confirmBeforeOpenLink,
    LinkAction? linkAction,
    bool? rememberWindow,
    bool? startOnLastSection,
    bool? confirmBeforeDelete,
  }) {
    return AppSettings(
      viewMode: viewMode ?? this.viewMode,
      themeMode: themeMode ?? this.themeMode,
      lightSeed: lightSeed ?? this.lightSeed,
      darkSeed: darkSeed ?? this.darkSeed,
      fontSize: fontSize ?? this.fontSize,
      density: density ?? this.density,
      defaultSort: defaultSort ?? this.defaultSort,
      confirmBeforeOpenLink:
          confirmBeforeOpenLink ?? this.confirmBeforeOpenLink,
      linkAction: linkAction ?? this.linkAction,
      rememberWindow: rememberWindow ?? this.rememberWindow,
      startOnLastSection: startOnLastSection ?? this.startOnLastSection,
      confirmBeforeDelete: confirmBeforeDelete ?? this.confirmBeforeDelete,
    );
  }
}
