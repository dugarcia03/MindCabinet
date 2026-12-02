import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:mind_cabinet/data/image_store.dart';
import 'package:mind_cabinet/data/repositories/content_repository.dart';
import 'package:mind_cabinet/data/repositories/type_repository.dart';
import 'package:mind_cabinet/models/content_item.dart';
import 'package:mind_cabinet/models/content_type.dart';
import 'package:mind_cabinet/models/related_link.dart';

/// Result of an import/restore operation (for user feedback).
class ImportResult {
  final int typesImported;
  final int itemsImported;
  const ImportResult(this.typesImported, this.itemsImported);
}

/// Serializes the whole library to/from JSON and computes storage stats.
///
/// Images are referenced by their original URL only (not embedded); they are
/// re-downloaded on the target machine via the normal retry logic.
class BackupService {
  BackupService(this._content, this._types);

  final ContentRepository _content;
  final TypeRepository _types;

  static const int schemaVersion = 1;

  // ---------- Export ----------

  /// Build the full library as a JSON string.
  String exportJson() {
    final data = <String, dynamic>{
      'app': 'MindCabinet',
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'types': _types.getAllTypes().map(_typeToMap).toList(),
      'items': _content.getAllItems().map(_itemToMap).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Map<String, dynamic> _typeToMap(ContentType t) => {
        'id': t.id,
        'name': t.name,
        'iconCodePoint': t.iconCodePoint,
        'createdAt': t.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _itemToMap(ContentItem i) => {
        'id': i.id,
        'title': i.title,
        'typeId': i.typeId,
        'description': i.description,
        'links': i.links
            .map((l) => {'label': l.label, 'url': l.url, 'note': l.note})
            .toList(),
        'createdAt': i.createdAt.toIso8601String(),
        'updatedAt': i.updatedAt.toIso8601String(),
        // Only the source URL travels; local path is machine-specific.
        'imageUrl': i.imageUrl,
        'imageAlignment': i.imageAlignment,
      };

  // ---------- Import / Restore ----------

  /// Parse a JSON string into (types, items). Throws [FormatException] if the
  /// payload is not a recognizable MindCabinet export.
  (List<ContentType>, List<ContentItem>) _parse(String jsonStr) {
    final decoded = jsonDecode(jsonStr);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Archivo no válido.');
    }
    if (decoded['app'] != 'MindCabinet') {
      throw const FormatException('Este archivo no es una copia de MindCabinet.');
    }

    final types = <ContentType>[];
    for (final raw in (decoded['types'] as List? ?? const [])) {
      final m = raw as Map<String, dynamic>;
      types.add(ContentType(
        id: m['id'] as String,
        name: m['name'] as String,
        iconCodePoint: (m['iconCodePoint'] as num?)?.toInt(),
        createdAt: DateTime.tryParse(m['createdAt'] as String? ?? '') ??
            DateTime.now(),
      ));
    }

    final items = <ContentItem>[];
    for (final raw in (decoded['items'] as List? ?? const [])) {
      final m = raw as Map<String, dynamic>;
      final links = <RelatedLink>[];
      for (final lraw in (m['links'] as List? ?? const [])) {
        final lm = lraw as Map<String, dynamic>;
        links.add(RelatedLink(
          label: lm['label'] as String? ?? '',
          url: lm['url'] as String? ?? '',
          note: lm['note'] as String?,
        ));
      }
      items.add(ContentItem(
        id: m['id'] as String,
        title: m['title'] as String? ?? '',
        typeId: m['typeId'] as String? ?? '',
        description: m['description'] as String? ?? '',
        links: links,
        createdAt: DateTime.tryParse(m['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(m['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        imageUrl: m['imageUrl'] as String?,
        // Local path intentionally not restored; it will be re-downloaded.
        imagePath: null,
        imageAlignment: (m['imageAlignment'] as num?)?.toInt(),
      ));
    }
    return (types, items);
  }

  /// Merge import: add/update by id, keep everything else.
  Future<ImportResult> importMerge(String jsonStr) async {
    final (types, items) = _parse(jsonStr);
    for (final t in types) {
      await _types.saveType(t);
    }
    for (final i in items) {
      await _content.saveItem(i);
    }
    return ImportResult(types.length, items.length);
  }

  /// Restore: wipe everything, then load the backup. Also removes cached
  /// images so they re-download fresh.
  Future<ImportResult> restoreReplace(String jsonStr) async {
    final (types, items) = _parse(jsonStr);
    // Remove cached image files (while items still exist to know their ids),
    // then wipe the boxes and load the backup.
    await _clearImageCache();
    await _content.clearAll();
    await _types.clearAll();
    for (final t in types) {
      await _types.saveType(t);
    }
    for (final i in items) {
      await _content.saveItem(i);
    }
    return ImportResult(types.length, items.length);
  }

  Future<void> _clearImageCache() async {
    for (final item in _content.getAllItems()) {
      await ImageStore.instance.deleteFor(item.id);
    }
  }

  // ---------- Storage info ----------

  /// Absolute path of the app's local data directory.
  Future<String> dataDirectoryPath() async {
    final dir = await getApplicationSupportDirectory();
    return dir.path;
  }

  /// Total bytes used by the app's data directory (Hive boxes + images).
  Future<int> usedBytes() async {
    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } catch (_) {/* skip unreadable */}
      }
    }
    return total;
  }

  /// Human-readable size string.
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    const units = ['KB', 'MB', 'GB'];
    double size = bytes / 1024;
    int unit = 0;
    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.toStringAsFixed(1)} ${units[unit]}';
  }
}
