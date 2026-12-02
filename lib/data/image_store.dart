import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Downloads and caches content images on local disk so they display offline.
///
/// Files live in the app's private support directory under `images/`.
/// The user never manages these files directly.
class ImageStore {
  ImageStore._();
  static final ImageStore instance = ImageStore._();

  Directory? _dir;

  Future<Directory> _imagesDir() async {
    if (_dir != null) return _dir!;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}images');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  /// Guess a file extension from a URL (defaults to .img).
  String _extensionForUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    final dot = path.lastIndexOf('.');
    if (dot == -1) return '.img';
    final ext = path.substring(dot).toLowerCase();
    // Keep only sane, short extensions.
    if (RegExp(r'^\.[a-z0-9]{2,5}$').hasMatch(ext)) return ext;
    return '.img';
  }

  /// True if a non-empty local file exists at [path].
  Future<bool> localExists(String? path) async {
    if (path == null || path.isEmpty) return false;
    final f = File(path);
    return await f.exists() && await f.length() > 0;
  }

  /// Download [url] and store it locally for item [id].
  /// Returns the local file path on success, or null on failure.
  Future<String?> download(String id, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;

    HttpClient? client;
    try {
      client = HttpClient();
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) return null;

      final bytes = await _collectBytes(response);
      if (bytes.isEmpty) return null;

      final dir = await _imagesDir();
      final ext = _extensionForUrl(url);
      final file =
          File('${dir.path}${Platform.pathSeparator}$id$ext');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (_) {
      return null; // no connection / bad host / etc.
    } finally {
      client?.close(force: true);
    }
  }

  Future<List<int>> _collectBytes(HttpClientResponse response) async {
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
    }
    return bytes;
  }

  /// Delete every cached file whose name starts with [id] (any extension).
  Future<void> deleteFor(String id) async {
    try {
      final dir = await _imagesDir();
      if (!await dir.exists()) return;
      await for (final entity in dir.list()) {
        if (entity is File) {
          final name = entity.uri.pathSegments.last;
          if (name.startsWith('$id.')) {
            await entity.delete();
          }
        }
      }
    } catch (_) {
      // best-effort cleanup
    }
  }
}
