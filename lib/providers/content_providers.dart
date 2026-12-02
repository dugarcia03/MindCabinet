import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/data/repositories/content_repository.dart';
import 'package:mind_cabinet/models/content_item.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository();
});

/// Reactive source of truth: all items from Hive.
class ContentListNotifier extends Notifier<List<ContentItem>> {
  @override
  List<ContentItem> build() => _repo.getAllItems();

  ContentRepository get _repo => ref.read(contentRepositoryProvider);

  void refresh() => state = _repo.getAllItems();

  Future<void> saveItem(ContentItem item) async {
    await _repo.saveItem(item);
    refresh();
  }

  Future<void> deleteItem(String id) async {
    await _repo.deleteItem(id);
    refresh();
  }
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

/// Currently selected type in the sidebar. null = "Resumen" (summary view).
final selectedTypeProvider = StateProvider<String?>((ref) => null);

/// Free-text query (matches title + description).
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Current sort mode.
final sortModeProvider = StateProvider<SortMode>((ref) => SortMode.nameAsc);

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
    switch (sort) {
      case SortMode.nameAsc:
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      case SortMode.nameDesc:
        return b.title.toLowerCase().compareTo(a.title.toLowerCase());
      case SortMode.createdNewest:
        return b.createdAt.compareTo(a.createdAt);
      case SortMode.createdOldest:
        return a.createdAt.compareTo(b.createdAt);
    }
  });
  return list;
});
