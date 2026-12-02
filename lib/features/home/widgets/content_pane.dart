import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/features/content/content_detail_dialog.dart';
import 'package:mind_cabinet/features/content/content_form_dialog.dart';
import 'package:mind_cabinet/features/content/widgets/content_image.dart';
import 'package:mind_cabinet/features/types/type_form_dialog.dart';
import 'package:mind_cabinet/models/content_item.dart';
import 'package:mind_cabinet/models/content_type.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// Right pane shown when a type is selected: toolbar (search, sort, view,
/// add) + the filtered/sorted content as grid or list.
class ContentPane extends ConsumerStatefulWidget {
  const ContentPane({super.key});

  @override
  ConsumerState<ContentPane> createState() => _ContentPaneState();
}

class _ContentPaneState extends ConsumerState<ContentPane> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Keep the field in sync with the provider (e.g. when it is reset).
    _searchController.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTypeId = ref.watch(selectedTypeProvider);
    final typesById = ref.watch(typeByIdProvider);
    final items = ref.watch(visibleContentProvider);
    final viewMode = ref.watch(settingsProvider).viewMode;
    final sortMode = ref.watch(sortModeProvider);

    final typeName = typesById[selectedTypeId]?.name ?? 'Contenido';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header + toolbar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(typeName,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => ContentFormDialog.show(
                      context,
                      initialTypeId: selectedTypeId,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Añadir'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Search
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Buscar por título o descripción…',
                        border: const OutlineInputBorder(),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(searchQueryProvider.notifier)
                                      .state = '';
                                  setState(() {});
                                },
                              ),
                      ),
                      onChanged: (v) {
                        ref.read(searchQueryProvider.notifier).state = v;
                        setState(() {}); // refresh clear button
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Sort
                  DropdownButton<SortMode>(
                    value: sortMode,
                    borderRadius: BorderRadius.circular(8),
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(sortModeProvider.notifier).state = v;
                      }
                    },
                    items: [
                      for (final m in SortMode.values)
                        DropdownMenuItem(value: m, child: Text(m.label)),
                    ],
                  ),
                  const SizedBox(width: 8),
                  // View toggle
                  IconButton.outlined(
                    tooltip: viewMode == ViewMode.grid
                        ? 'Ver como lista'
                        : 'Ver como cuadrícula',
                    icon: Icon(viewMode == ViewMode.grid
                        ? Icons.view_list
                        : Icons.grid_view),
                    onPressed: () {
                      final next = viewMode == ViewMode.grid
                          ? ViewMode.list
                          : ViewMode.grid;
                      ref.read(settingsProvider.notifier).setViewMode(next);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Content
        Expanded(
          child: items.isEmpty
              ? _EmptyContent(hasSearch: ref.watch(searchQueryProvider).isNotEmpty)
              : (viewMode == ViewMode.grid
                  ? _ContentGrid(items: items, typesById: typesById)
                  : _ContentList(items: items, typesById: typesById)),
        ),
      ],
    );
  }
}

class _EmptyContent extends StatelessWidget {
  final bool hasSearch;
  const _EmptyContent({required this.hasSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(hasSearch ? Icons.search_off : Icons.inbox_outlined,
              size: 56, color: Colors.grey),
          const SizedBox(height: 12),
          Text(hasSearch
              ? 'Sin resultados para tu búsqueda.'
              : 'Aún no hay contenido de este tipo.'),
          if (!hasSearch) ...[
            const SizedBox(height: 4),
            const Text('Pulsa "Añadir" para crear el primero.',
                style: TextStyle(color: Colors.grey)),
          ],
        ],
      ),
    );
  }
}

class _ContentList extends ConsumerWidget {
  final List<ContentItem> items;
  final Map<String, ContentType> typesById;
  const _ContentList({required this.items, required this.typesById});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final item = items[index];
        final icon = iconFromCodePoint(typesById[item.typeId]?.iconCodePoint);
        return Card(
          child: ListTile(
            leading: ContentImage(
              item: item,
              placeholderIcon: icon,
              height: 48,
              width: 48,
              borderRadius: BorderRadius.circular(8),
            ),
            title: Text(item.title),
            subtitle: item.description.isEmpty
                ? null
                : Text(item.description,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: _CardActions(item: item),
            onTap: () => ContentDetailDialog.show(context, item.id),
          ),
        );
      },
    );
  }
}

class _ContentGrid extends StatelessWidget {
  final List<ContentItem> items;
  final Map<String, ContentType> typesById;
  const _ContentGrid({required this.items, required this.typesById});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        // Square image (~ card width) + title/type/description + actions row.
        mainAxisExtent: 400,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final type = typesById[item.typeId];
        final icon = iconFromCodePoint(type?.iconCodePoint);
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ContentDetailDialog.show(context, item.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Square image / placeholder header (full card width).
                AspectRatio(
                  aspectRatio: 1,
                  child: ContentImage(
                    item: item,
                    placeholderIcon: icon,
                    width: double.infinity,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (type != null) ...[
                        const SizedBox(height: 4),
                        _TypeTag(label: type.name),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        item.description.isEmpty
                            ? 'Sin descripción'
                            : item.description,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Footer actions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      if (item.links.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.link, size: 15),
                        const SizedBox(width: 3),
                        Text('${item.links.length}',
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                      const Spacer(),
                      _CardActions(item: item),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Small colored tag showing the content type name.
class _TypeTag extends StatelessWidget {
  final String label;
  const _TypeTag({required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
      ),
    );
  }
}

/// Quick view / edit / delete icons shown on each card.
class _CardActions extends ConsumerWidget {
  final ContentItem item;
  const _CardActions({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility_outlined),
          iconSize: 18,
          tooltip: 'Ver',
          visualDensity: VisualDensity.compact,
          onPressed: () => ContentDetailDialog.show(context, item.id),
        ),
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          iconSize: 18,
          tooltip: 'Editar',
          visualDensity: VisualDensity.compact,
          onPressed: () => ContentFormDialog.show(context, itemToEdit: item),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          iconSize: 18,
          tooltip: 'Eliminar',
          visualDensity: VisualDensity.compact,
          onPressed: () => _confirmDelete(context, ref),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar contenido?'),
        content: Text(
            'Se eliminará "${item.title}". Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(contentListProvider.notifier).deleteItem(item.id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
