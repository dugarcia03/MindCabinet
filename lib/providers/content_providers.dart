import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/data/image_store.dart';
import 'package:mind_cabinet/data/repositories/content_repository.dart';
import 'package:mind_cabinet/models/content_item.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository();
});

/// Reactive source of truth: all items from Hive.
class ContentListNotifier extends Notifier<List<ContentItem>> {
  @override
  List<ContentItem> build() {
    final items = _repo.getAllItems();
    // Fire-and-forget: try to fetch any images that are missing locally.
    Future.microtask(_downloadMissingImages);
    return items;
  }

  ContentRepository get _repo => ref.read(contentRepositoryProvider);
  ImageStore get _images => ImageStore.instance;

  void refresh() => state = _repo.getAllItems();

  /// Save an item. If its [imageUrl] changed (or has no local copy yet),
  /// download it; keep the item (with placeholder) if download fails.
  ///
  /// [previous] is the item before editing, used to detect URL changes and
  /// clean up a replaced image file.
  Future<void> saveItem(ContentItem item, {ContentItem? previous}) async {
    final oldUrl = previous?.imageUrl;
    final oldPath = previous?.imagePath;
    final urlChanged = oldUrl != item.imageUrl;

    var toSave = item;

    if (item.imageUrl == null || item.imageUrl!.trim().isEmpty) {
      // No image requested: drop any previous local file.
      if (oldPath != null) await _images.deleteFor(item.id);
      toSave = item.withImage(imageUrl: null, imagePath: null);
    } else if (urlChanged) {
      // New/changed URL: remove old file, try to download the new one.
      if (oldPath != null) await _images.deleteFor(item.id);
      final localPath = await _images.download(item.id, item.imageUrl!);
      // If download fails, keep the URL so we can retry later (placeholder now).
      toSave = item.withImage(imageUrl: item.imageUrl, imagePath: localPath);
    } else {
      // Same URL: keep whatever local path we had.
      toSave = item.withImage(imageUrl: item.imageUrl, imagePath: oldPath);
    }

    await _repo.saveItem(toSave);
    refresh();
  }

  Future<void> deleteItem(String id) async {
    await _images.deleteFor(id);
    await _repo.deleteItem(id);
    refresh();
  }

  /// Retry downloading images for items that have a URL but no valid local file
  /// (e.g. there was no connection when they were created).
  Future<void> _downloadMissingImages() async {
    var changed = false;
    for (final item in _repo.getAllItems()) {
      final url = item.imageUrl;
      if (url == null || url.trim().isEmpty) continue;
      if (await _images.localExists(item.imagePath)) continue;
      final path = await _images.download(item.id, url);
      if (path != null) {
        await _repo.saveItem(item.withImage(imageUrl: url, imagePath: path));
        changed = true;
      }
    }
    if (changed) refresh();
  }

  /// Public trigger to retry pending downloads (e.g. from a detail view).
  Future<void> retryPendingDownloads() => _downloadMissingImages();
}

final contentListProvider =
    NotifierProvider<ContentListNotifier, List<ContentItem>>(
        ContentListNotifier.new);

/// Count of items per typeId (for the sidebar badges and summary).
final countByTypeProvider = Provider<Map<String, int>>((ref) {
  final items = ref.watch(contentListProvider);
  final map = <String, int>{};
  for (final item in items) {
    map[item.typeId] = (map[item.typeId] ?? 0) + 1;
  }
  return map;
});

// ---- Filter / search / sort state ----
//
// Riverpod 3 removed StateProvider, so we use small Notifiers that expose a
// public `state` setter. Consumers keep using `ref.read(x.notifier).state = v`.

/// A minimal mutable-state notifier with an initial value.
class _ValueNotifier<T> extends Notifier<T> {
  _ValueNotifier(this._initial);
  final T _initial;

  @override
  T build() => _initial;

  void set(T value) => state = value;
}

/// Currently selected type in the sidebar. null = "Biblioteca" (all items).
///
/// Honors "iniciar en la última sección": on first build, if that setting is
/// on and a valid last section was stored, it restores it. Also persists the
/// current section so the next launch can restore it.
class SelectedTypeNotifier extends Notifier<String?> {
  @override
  String? build() {
    final settings = ref.read(settingsProvider);
    if (!settings.startOnLastSection) return null;
    final last = ref.read(settingsProvider.notifier).lastSection;
    if (last == null || last.isEmpty) return null;
    // Restore only if the type still exists; otherwise fall back to Library.
    final exists = ref.read(typeRepositoryProvider).getTypeById(last) != null;
    return exists ? last : null;
  }

  /// Select a section (null = Library) and persist it as the last section.
  void select(String? value) {
    state = value;
    ref.read(settingsProvider.notifier).saveLastSection(value);
  }
}

final selectedTypeProvider =
    NotifierProvider<SelectedTypeNotifier, String?>(SelectedTypeNotifier.new);

/// Confirmed, global search query (matches title + description). It is only
/// updated when the user presses Enter / submits, and is shared across all
/// sections. In-progress typing lives locally in each pane's controller.
final searchQueryProvider =
    NotifierProvider<_ValueNotifier<String>, String>(
        () => _ValueNotifier<String>(''));

/// Active sort mode. Initialized from the user's saved default sort.
class SortModeNotifier extends Notifier<SortMode> {
  @override
  SortMode build() => ref.read(settingsProvider).defaultSort;

  void set(SortMode value) => state = value;
}

final sortModeProvider =
    NotifierProvider<SortModeNotifier, SortMode>(SortModeNotifier.new);

/// The content shown in the right pane: all items passed through
/// search -> type filter -> sort, combined.
final visibleContentProvider = Provider<List<ContentItem>>((ref) {
  final all = ref.watch(contentListProvider);
  final selectedType = ref.watch(selectedTypeProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final sort = ref.watch(sortModeProvider);

  Iterable<ContentItem> result = all;

  // Filter by selected type (summary view shows everything).
  if (selectedType != null) {
    result = result.where((i) => i.typeId == selectedType);
  }

  // Search across title + description.
  if (query.isNotEmpty) {
    result = result.where((i) =>
        i.title.toLowerCase().contains(query) ||
        i.description.toLowerCase().contains(query));
  }

  final list = result.toList();
  list.sort((a, b) {
    return switch (sort) {
      SortMode.nameAsc =>
        a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      SortMode.nameDesc =>
        b.title.toLowerCase().compareTo(a.title.toLowerCase()),
      SortMode.createdNewest => b.createdAt.compareTo(a.createdAt),
      SortMode.createdOldest => a.createdAt.compareTo(b.createdAt),
    };
  });
  return list;
});
