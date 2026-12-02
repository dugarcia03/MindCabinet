import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/features/content/content_form_dialog.dart';
import 'package:mind_cabinet/features/content/link_handler.dart';
import 'package:mind_cabinet/features/content/widgets/content_image.dart';
import 'package:mind_cabinet/features/types/type_form_dialog.dart';
import 'package:mind_cabinet/models/content_item.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// Read-only detail view of a content item, with edit/delete actions and
/// clickable related links.
class ContentDetailDialog extends ConsumerWidget {
  final String itemId;
  const ContentDetailDialog({super.key, required this.itemId});

  static Future<void> show(BuildContext context, String itemId) {
    return showDialog(
      context: context,
      builder: (_) => ContentDetailDialog(itemId: itemId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the list so the dialog updates if the item changes.
    final items = ref.watch(contentListProvider);
    final item = items.where((i) => i.id == itemId).firstOrNull;
    final typesById = ref.watch(typeByIdProvider);
    final isCopy =
        ref.watch(settingsProvider).linkAction == LinkAction.copy;

    if (item == null) {
      return const AlertDialog(
        content: Text('Este contenido ya no existe.'),
      );
    }

    final typeName = typesById[item.typeId]?.name ?? 'Sin tipo';

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(item.title)),
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar',
            onPressed: () {
              Navigator.pop(context);
              ContentFormDialog.show(context, itemToEdit: item);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar',
            onPressed: () => _confirmDelete(context, ref, item),
          ),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.imagePath != null || item.imageUrl != null) ...[
                ContentImage(
                  item: item,
                  placeholderIcon:
                      iconFromCodePoint(typesById[item.typeId]?.iconCodePoint),
                  height: 220,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 16),
              ],
              Chip(label: Text(typeName)),
              const SizedBox(height: 16),
              if (item.description.isNotEmpty) ...[
                Text(item.description,
                    style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 20),
              ],
              Text('Enlaces relacionados',
                  style: Theme.of(context).textTheme.titleMedium),
              const Divider(),
              if (item.links.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Sin enlaces.'),
                )
              else
                ...item.links.map((link) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.link),
                      title: Text(link.label),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(link.url,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          if (link.note != null && link.note!.isNotEmpty)
                            Text(link.note!,
                                style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(
                            isCopy ? Icons.copy : Icons.open_in_new),
                        tooltip: isCopy ? 'Copiar' : 'Abrir',
                        onPressed: () =>
                            handleLinkTap(context, ref, link.url),
                      ),
                      onTap: () => handleLinkTap(context, ref, link.url),
                    )),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, ContentItem item) {
    // Respect the "confirm before delete" setting.
    if (!ref.read(settingsProvider).confirmBeforeDelete) {
      ref.read(contentListProvider.notifier).deleteItem(item.id);
      Navigator.pop(context); // close the detail dialog
      return;
    }
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar contenido?'),
        content: Text('Se eliminará "${item.title}". Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(contentListProvider.notifier).deleteItem(item.id);
              Navigator.pop(dialogContext); // confirm dialog
              Navigator.pop(context); // detail dialog
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
