import 'package:hive_ce/hive.dart';
import 'package:mind_cabinet/models/content_item.dart';

/// CRUD for [ContentItem] on a local Hive box. No external services.
class ContentRepository {
  static const String boxName = 'content_items';

  Box<ContentItem> get _box => Hive.box<ContentItem>(boxName);

  /// Create or update an item.
  Future<void> saveItem(ContentItem item) async {
    await _box.put(item.id, item);
  }

  List<ContentItem> getAllItems() => _box.values.toList();

  ContentItem? getItemById(String id) => _box.get(id);

  Future<void> deleteItem(String id) async {
    await _box.delete(id);
  }

  /// How many items reference a given type.
  int countByType(String typeId) =>
      _box.values.where((i) => i.typeId == typeId).length;

  Future<void> clearAll() async {
    await _box.clear();
  }
}
