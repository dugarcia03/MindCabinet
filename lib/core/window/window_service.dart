import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:window_manager/window_manager.dart';

import 'package:mind_cabinet/providers/settings_provider.dart';

/// Initializes the desktop window: sets a sensible default size, restores the
/// saved bounds when the user enabled "remember window", and persists bounds
/// as the window is resized/moved.
///
/// All failures are swallowed so a problem here never blocks app startup.
class WindowService with WindowListener {
  WindowService._();
  static final WindowService instance = WindowService._();

  static const Size _defaultSize = Size(1200, 800);
  static const Size _minSize = Size(820, 560);

  bool _enabled = false;

  /// Only desktop platforms support window management.
  static bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  Box get _box => Hive.box(SettingsNotifier.boxName);

  /// Call after Hive is initialized but before runApp.
  Future<void> init() async {
    if (!_isDesktop) return;
    try {
      await windowManager.ensureInitialized();

      final remember = _box.get('rememberWindow') as bool? ?? true;
      _enabled = remember;

      final bounds = _readBounds();

      final options = WindowOptions(
        size: (remember && bounds != null)
            ? Size(bounds.width, bounds.height)
            : _defaultSize,
        minimumSize: _minSize,
        center: !(remember && bounds != null),
        title: 'MindCabinet',
      );

      await windowManager.waitUntilReadyToShow(options, () async {
        if (remember && bounds != null) {
          await windowManager.setBounds(bounds);
        }
        await windowManager.show();
        await windowManager.focus();
      });

      windowManager.addListener(this);
    } catch (_) {
      // Window management unavailable: continue with default behavior.
    }
  }

  Rect? _readBounds() {
    final raw = _box.get('windowBounds') as String?;
    if (raw == null) return null;
    final parts = raw.split(',');
    if (parts.length != 4) return null;
    final nums = parts.map(double.tryParse).toList();
    if (nums.any((n) => n == null)) return null;
    final x = nums[0]!, y = nums[1]!, w = nums[2]!, h = nums[3]!;
    if (w <= 0 || h <= 0) return null;
    return Rect.fromLTWH(x, y, w, h);
  }

  Future<void> _persistBounds() async {
    if (!_enabled) return;
    try {
      final b = await windowManager.getBounds();
      _box.put('windowBounds', '${b.left},${b.top},${b.width},${b.height}');
    } catch (_) {/* ignore */}
  }

  /// Called by settings when the toggle changes, so new windows behave right.
  void setEnabled(bool value) {
    _enabled = value;
    if (value) _persistBounds();
  }

  @override
  void onWindowResized() => _persistBounds();

  @override
  void onWindowMoved() => _persistBounds();
}
