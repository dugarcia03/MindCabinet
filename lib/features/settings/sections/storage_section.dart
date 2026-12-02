import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:mind_cabinet/data/backup_service.dart';
import 'package:mind_cabinet/features/settings/settings_screen.dart';
import 'package:mind_cabinet/providers/backup_provider.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// Storage & data: location, stats, export/import, backup/restore.
class StorageSection extends ConsumerStatefulWidget {
  const StorageSection({super.key});

  @override
  ConsumerState<StorageSection> createState() => _StorageSectionState();
}

class _StorageSectionState extends ConsumerState<StorageSection> {
  String? _dataPath;
  int _usedBytes = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  Future<void> _loadStorageInfo() async {
    final service = ref.read(backupServiceProvider);
    final path = await service.dataDirectoryPath();
    final bytes = await service.usedBytes();
    if (!mounted) return;
    setState(() {
      _dataPath = path;
      _usedBytes = bytes;
      _loading = false;
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export({required bool asBackup}) async {
    final service = ref.read(backupServiceProvider);
    final json = service.exportJson();
    final bytes = Uint8List.fromList(utf8.encode(json));

    final now = DateTime.now();
    final stamp = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final suggested = asBackup
        ? 'mindcabinet-backup-$stamp.json'
        : 'mindcabinet-export-$stamp.json';

    try {
      final savedPath = await FilePicker.platform.saveFile(
        dialogTitle: asBackup ? 'Guardar copia de seguridad' : 'Exportar biblioteca',
        fileName: suggested,
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );
      if (savedPath == null) return; // user cancelled
      // Some platforms return the path but don't write bytes themselves.
      final file = File(savedPath);
      if (!await file.exists() || await file.length() == 0) {
        await file.writeAsBytes(bytes, flush: true);
      }
      _snack(asBackup ? 'Copia de seguridad creada.' : 'Biblioteca exportada.');
    } catch (e) {
      _snack('No se pudo guardar el archivo.');
    }
  }

  Future<String?> _pickJsonText() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Selecciona un archivo JSON',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final f = result.files.single;
    if (f.bytes != null) return utf8.decode(f.bytes!);
    if (f.path != null) return File(f.path!).readAsString();
    return null;
  }

  Future<void> _import() async {
    final service = ref.read(backupServiceProvider);
    try {
      final jsonStr = await _pickJsonText();
      if (jsonStr == null) return;
      final res = await service.importMerge(jsonStr);
      _afterLoad();
      _snack('Importados ${res.itemsImported} elemento(s) y '
          '${res.typesImported} tipo(s).');
    } on FormatException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('No se pudo importar el archivo.');
    }
  }

  Future<void> _restore() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Restaurar copia de seguridad?'),
        content: const Text(
          'Se eliminará TODO el contenido actual y se reemplazará por el de la '
          'copia seleccionada. Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reemplazar todo'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final service = ref.read(backupServiceProvider);
    try {
      final jsonStr = await _pickJsonText();
      if (jsonStr == null) return;
      final res = await service.restoreReplace(jsonStr);
      _afterLoad();
      _snack('Restaurados ${res.itemsImported} elemento(s) y '
          '${res.typesImported} tipo(s).');
    } on FormatException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('No se pudo restaurar el archivo.');
    }
  }

  /// Refresh the in-memory lists, re-check storage stats, and trigger a
  /// background image re-download for any item missing a local copy.
  void _afterLoad() {
    ref.read(typeListProvider.notifier).refresh();
    ref.read(contentListProvider.notifier).refresh();
    ref.read(contentListProvider.notifier).retryPendingDownloads();
    ref.read(selectedTypeProvider.notifier).select(null);
    _loadStorageInfo();
  }

  Future<void> _openDataFolder() async {
    if (_dataPath == null) return;
    final uri = Uri.file(_dataPath!);
    final ok = await launchUrl(uri);
    if (!ok) _snack('No se pudo abrir la carpeta.');
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(contentListProvider);
    final types = ref.watch(typeListProvider);
    final linkCount =
        items.fold<int>(0, (sum, i) => sum + i.links.length);
    final withImages =
        items.where((i) => (i.imageUrl ?? '').isNotEmpty).length;

    return SettingsSectionScaffold(
      title: 'Almacenamiento y datos',
      subtitle: 'Administra la información guardada localmente.',
      children: [
        SettingsGroup(
          label: 'Ubicación de almacenamiento',
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Carpeta de datos local:'),
                    const SizedBox(height: 4),
                    SelectableText(
                      _loading ? 'Cargando…' : (_dataPath ?? 'Desconocida'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _openDataFolder,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Abrir carpeta'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          label: 'Registros y espacio',
          children: [
            _StatTile(label: 'Elementos', value: '${items.length}'),
            _StatTile(label: 'Tipos', value: '${types.length}'),
            _StatTile(label: 'Enlaces', value: '$linkCount'),
            _StatTile(label: 'Elementos con imagen', value: '$withImages'),
            _StatTile(
              label: 'Espacio utilizado',
              value: _loading ? '…' : BackupService.formatBytes(_usedBytes),
            ),
          ],
        ),
        SettingsGroup(
          label: 'Exportar e importar',
          children: [
            _ActionTile(
              icon: Icons.upload_file,
              title: 'Exportar biblioteca',
              subtitle: 'Guarda todo el contenido en un archivo JSON.',
              onTap: () => _export(asBackup: false),
            ),
            _ActionTile(
              icon: Icons.download,
              title: 'Importar registros',
              subtitle: 'Añade registros desde un JSON (combina por ID).',
              onTap: _import,
            ),
          ],
        ),
        SettingsGroup(
          label: 'Copias de seguridad',
          children: [
            _ActionTile(
              icon: Icons.backup_outlined,
              title: 'Crear copia de seguridad',
              subtitle: 'Exporta con nombre y fecha de respaldo.',
              onTap: () => _export(asBackup: true),
            ),
            _ActionTile(
              icon: Icons.settings_backup_restore,
              title: 'Restaurar copia de seguridad',
              subtitle: 'Reemplaza TODO el contenido por el de la copia.',
              onTap: _restore,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
