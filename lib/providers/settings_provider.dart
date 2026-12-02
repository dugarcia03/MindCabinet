import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:mind_cabinet/core/settings/app_settings.dart';

/// Settings persisted in a tiny Hive box so the chosen view survives restarts.
class SettingsNotifier extends Notifier<AppSettings> {
  static const String boxName = 'settings';
  static const String _viewModeKey = 'viewMode';

  Box get _box => Hive.box(boxName);

  @override
  AppSettings build() {
    final stored = _box.get(_viewModeKey) as String?;
    final mode = ViewMode.values.firstWhere(
      (m) => m.name == stored,
      orElse: () => ViewMode.grid,
    );
    return AppSettings(viewMode: mode);
  }

  void setViewMode(ViewMode mode) {
    _box.put(_viewModeKey, mode.name);
    state = state.copyWith(viewMode: mode);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
