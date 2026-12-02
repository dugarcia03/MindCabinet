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

/// Immutable bag of user preferences (persisted in Hive).
class AppSettings {
  final ViewMode viewMode;

  const AppSettings({
    this.viewMode = ViewMode.grid,
  });

  AppSettings copyWith({ViewMode? viewMode}) {
    return AppSettings(viewMode: viewMode ?? this.viewMode);
  }
}
