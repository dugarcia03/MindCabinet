import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_cabinet/data/repositories/type_repository.dart';
import 'package:mind_cabinet/models/content_type.dart';

final typeRepositoryProvider = Provider<TypeRepository>((ref) {
  return TypeRepository();
});

/// Reactive list of user-created content types (sorted by name).
class TypeListNotifier extends Notifier<List<ContentType>> {
  @override
  List<ContentType> build() => _sorted(_repo.getAllTypes());

  TypeRepository get _repo => ref.read(typeRepositoryProvider);

  List<ContentType> _sorted(List<ContentType> list) {
    final copy = [...list]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return copy;
  }

  void refresh() => state = _sorted(_repo.getAllTypes());

  Future<void> saveType(ContentType type) async {
    await _repo.saveType(type);
    refresh();
  }

  Future<void> deleteType(String id) async {
    await _repo.deleteType(id);
    refresh();
  }

  bool nameExists(String name, {String? exceptId}) =>
      _repo.nameExists(name, exceptId: exceptId);
}

final typeListProvider =
    NotifierProvider<TypeListNotifier, List<ContentType>>(TypeListNotifier.new);

/// Convenience lookup: typeId -> ContentType.
final typeByIdProvider = Provider<Map<String, ContentType>>((ref) {
  final types = ref.watch(typeListProvider);
  return {for (final t in types) t.id: t};
});
