import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:mind_cabinet/models/content_type.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// A small set of icons the user can pick for a type.
const Map<String, IconData> kTypeIconChoices = {
  'collections': Icons.collections_bookmark,
  'movie': Icons.movie_outlined,
  'tv': Icons.tv,
  'music': Icons.music_note,
  'book': Icons.menu_book,
  'doc': Icons.description_outlined,
  'video': Icons.ondemand_video,
  'podcast': Icons.podcasts,
  'star': Icons.star_outline,
  'link': Icons.link,
};

/// Dialog to create or edit a [ContentType].
/// Pass [typeToEdit] = null to create.
class TypeFormDialog extends ConsumerStatefulWidget {
  final ContentType? typeToEdit;
  const TypeFormDialog({super.key, this.typeToEdit});

  static Future<void> show(BuildContext context, {ContentType? typeToEdit}) {
    return showDialog(
      context: context,
      builder: (_) => TypeFormDialog(typeToEdit: typeToEdit),
    );
  }

  @override
  ConsumerState<TypeFormDialog> createState() => _TypeFormDialogState();
}

class _TypeFormDialogState extends ConsumerState<TypeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late int _selectedIconCodePoint;

  @override
  void initState() {
    super.initState();
    final t = widget.typeToEdit;
    if (t != null) {
      _nameController.text = t.name;
      _selectedIconCodePoint =
          t.iconCodePoint ?? kTypeIconChoices.values.first.codePoint;
    } else {
      _selectedIconCodePoint = kTypeIconChoices.values.first.codePoint;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(typeListProvider.notifier);
    final name = _nameController.text.trim();
    final editing = widget.typeToEdit;

    final type = ContentType(
      id: editing?.id ?? const Uuid().v4(),
      name: name,
      iconCodePoint: _selectedIconCodePoint,
      createdAt: editing?.createdAt ?? DateTime.now(),
    );
    notifier.saveType(type);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.typeToEdit != null;
    return AlertDialog(
      title: Text(isEdit ? 'Editar tipo' : 'Nuevo tipo'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nombre del tipo',
                  hintText: 'Ej. Película, Libro, Podcast…',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return 'Escribe un nombre';
                  final exists = ref.read(typeListProvider.notifier).nameExists(
                        v,
                        exceptId: widget.typeToEdit?.id,
                      );
                  if (exists) return 'Ya existe un tipo con ese nombre';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Icono', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kTypeIconChoices.values.map((icon) {
                  final selected = icon.codePoint == _selectedIconCodePoint;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () =>
                        setState(() => _selectedIconCodePoint = icon.codePoint),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          width: selected ? 2 : 1,
                        ),
                        color: selected
                            ? Theme.of(context)
                                .colorScheme
                                .primaryContainer
                                .withValues(alpha: 0.5)
                            : null,
                      ),
                      child: Icon(icon),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEdit ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}

/// Resolve a stored codepoint back to an IconData for display.
IconData iconFromCodePoint(int? codePoint) {
  if (codePoint == null) return Icons.collections_bookmark;
  for (final icon in kTypeIconChoices.values) {
    if (icon.codePoint == codePoint) return icon;
  }
  return Icons.collections_bookmark;
}
