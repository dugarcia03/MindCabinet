import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:mind_cabinet/features/types/type_form_dialog.dart';
import 'package:mind_cabinet/models/content_item.dart';
import 'package:mind_cabinet/models/content_type.dart';
import 'package:mind_cabinet/models/related_link.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// One editable related-link row in the form.
class _LinkRow {
  final TextEditingController labelController = TextEditingController();
  final TextEditingController urlController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  _LinkRow();

  _LinkRow.from(RelatedLink link) {
    labelController.text = link.label;
    urlController.text = link.url;
    noteController.text = link.note ?? '';
  }

  void dispose() {
    labelController.dispose();
    urlController.dispose();
    noteController.dispose();
  }
}

/// Dialog to create or edit a [ContentItem].
class ContentFormDialog extends ConsumerStatefulWidget {
  final ContentItem? itemToEdit;

  /// Pre-selected type (e.g. when adding from within a type view).
  final String? initialTypeId;

  const ContentFormDialog({super.key, this.itemToEdit, this.initialTypeId});

  static Future<void> show(
    BuildContext context, {
    ContentItem? itemToEdit,
    String? initialTypeId,
  }) {
    return showDialog(
      context: context,
      builder: (_) => ContentFormDialog(
        itemToEdit: itemToEdit,
        initialTypeId: initialTypeId,
      ),
    );
  }

  @override
  ConsumerState<ContentFormDialog> createState() => _ContentFormDialogState();
}

class _ContentFormDialogState extends ConsumerState<ContentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final List<_LinkRow> _linkRows = [];

  String? _selectedTypeId;

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    if (item != null) {
      _titleController.text = item.title;
      _descriptionController.text = item.description;
      _imageUrlController.text = item.imageUrl ?? '';
      _selectedTypeId = item.typeId;
      for (final link in item.links) {
        _linkRows.add(_LinkRow.from(link));
      }
    } else {
      _selectedTypeId = widget.initialTypeId;
    }
    _imageUrlController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    for (final row in _linkRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addLinkRow() => setState(() => _linkRows.add(_LinkRow()));

  void _removeLinkRow(int index) {
    setState(() {
      _linkRows[index].dispose();
      _linkRows.removeAt(index);
    });
  }

  Future<void> _createTypeInline() async {
    await TypeFormDialog.show(context);
    // After creating, if exactly one type exists, auto-select it.
    final types = ref.read(typeListProvider);
    if (_selectedTypeId == null && types.length == 1) {
      setState(() => _selectedTypeId = types.first.id);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTypeId == null) return;

    final links = _linkRows
        .where((r) => r.urlController.text.trim().isNotEmpty)
        .map((r) => RelatedLink(
              label: r.labelController.text.trim().isEmpty
                  ? r.urlController.text.trim()
                  : r.labelController.text.trim(),
              url: r.urlController.text.trim(),
              note: r.noteController.text.trim().isEmpty
                  ? null
                  : r.noteController.text.trim(),
            ))
        .toList();

    final editing = widget.itemToEdit;
    final now = DateTime.now();
    final imageUrl = _imageUrlController.text.trim();
    final item = ContentItem(
      id: editing?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      typeId: _selectedTypeId!,
      description: _descriptionController.text.trim(),
      links: links,
      createdAt: editing?.createdAt ?? now,
      updatedAt: now,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
    );

    ref
        .read(contentListProvider.notifier)
        .saveItem(item, previous: editing);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final types = ref.watch(typeListProvider);
    final isEdit = widget.itemToEdit != null;

    return AlertDialog(
      title: Text(isEdit ? 'Editar contenido' : 'Nuevo contenido'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Escribe un título' : null,
                ),
                const SizedBox(height: 16),

                // Type (required). If none exist, prompt to create one.
                if (types.isEmpty)
                  _NoTypesHint(onCreate: _createTypeInline)
                else
                  DropdownButtonFormField<String>(
                    initialValue: _selectedTypeId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Tipo',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final ContentType t in types)
                        DropdownMenuItem(value: t.id, child: Text(t.name)),
                    ],
                    validator: (v) => v == null ? 'Elige un tipo' : null,
                    onChanged: (v) => setState(() => _selectedTypeId = v),
                  ),
                if (types.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _createTypeInline,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nuevo tipo'),
                    ),
                  ),
                const SizedBox(height: 8),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    hintText: 'Sinopsis, comentarios, información adicional…',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 16),

                // Image URL + preview. The image is downloaded and stored
                // locally when saving, so it also shows offline afterwards.
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'URL de imagen (opcional)',
                    hintText: 'https://…/poster.jpg',
                    helperText:
                        'Se descargará y guardará para verla sin conexión.',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  validator: (v) {
                    final text = (v ?? '').trim();
                    if (text.isEmpty) return null;
                    final uri = Uri.tryParse(text);
                    if (uri == null || !uri.hasScheme) {
                      return 'URL no válida (incluye http/https)';
                    }
                    return null;
                  },
                ),
                if (_imageUrlController.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _imageUrlController.text.trim(),
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 140,
                        alignment: Alignment.center,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        child: const Text('Vista previa no disponible'),
                      ),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          height: 140,
                          alignment: Alignment.center,
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: const CircularProgressIndicator(),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Related links
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Enlaces relacionados',
                        style: Theme.of(context).textTheme.titleMedium),
                    TextButton.icon(
                      onPressed: _addLinkRow,
                      icon: const Icon(Icons.add),
                      label: const Text('Añadir enlace'),
                    ),
                  ],
                ),
                const Divider(),
                if (_linkRows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Añade videos, resúmenes, artículos u otras referencias.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ...List.generate(_linkRows.length, (index) {
                  final row = _linkRows[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: row.labelController,
                                decoration: const InputDecoration(
                                  labelText: 'Etiqueta',
                                  hintText: 'Ej. Video que me inspiró',
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              tooltip: 'Quitar enlace',
                              onPressed: () => _removeLinkRow(index),
                            ),
                          ],
                        ),
                        TextFormField(
                          controller: row.urlController,
                          decoration: const InputDecoration(
                            labelText: 'URL',
                            hintText: 'https://…',
                            isDense: true,
                          ),
                          validator: (v) {
                            final text = (v ?? '').trim();
                            if (text.isEmpty) return null; // empty row ignored
                            final uri = Uri.tryParse(text);
                            if (uri == null || !uri.hasScheme) {
                              return 'URL no válida (incluye http/https)';
                            }
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: row.noteController,
                          decoration: const InputDecoration(
                            labelText: 'Nota (opcional)',
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: types.isEmpty ? null : _save,
          child: Text(isEdit ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}

class _NoTypesHint extends StatelessWidget {
  final VoidCallback onCreate;
  const _NoTypesHint({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Aún no tienes tipos. Crea uno para poder clasificar el contenido.',
            ),
          ),
          FilledButton.tonal(
            onPressed: onCreate,
            child: const Text('Crear tipo'),
          ),
        ],
      ),
    );
  }
}
