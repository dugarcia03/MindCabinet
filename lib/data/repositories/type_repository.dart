import 'package:hive_ce/hive.dart';
import 'package:mind_cabinet/models/content_type.dart';

/// CRUD for user-created [ContentType]s on a local Hive box.
class TypeRepository {
  static const String boxName = 'content_types';

  Box<ContentType> get _box => Hive.box<ContentType>(boxName);

  Future<void> saveType(ContentType type) async {
    await _box.put(type.id, type);
  }

  List<ContentType> getAllTypes() => _box.values.toList();

  ContentType? getTypeById(String id) => _box.get(id);

  Future<void> deleteType(String id) async {
    await _box.delete(id);
  }

  /// True if a type with this name (case-insensitive) already exists,
  /// optionally excluding one id (used when renaming).
  bool nameExists(String name, {String? exceptId}) {
    final lower = name.trim().toLowerCase();
    return _box.values.any(
      (t) => t.id != exceptId && t.name.toLowerCase() == lower,
    );
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
