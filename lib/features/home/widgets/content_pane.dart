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

/// Main content pane with toolbar (search, sort, view, add) + grid/list.
///
/// Used for both "Biblioteca" (all items, [typeId] == null) and a single
/// content type. Search behaviour:
///  - Typing only updates the local field (a draft); it does NOT filter and
///    is NOT shared between sections.
///  - Pressing Enter / tapping the search icon confirms the query into the
///    global, shared [searchQueryProvider], which is what actually filters and
///    what every section displays on entry.
///  - Clearing the field (and submitting empty) resets the global query, so
///    all sections show everything again.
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
    // Show the confirmed global query when this pane appears.
    _searchController.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    // Confirm the draft into the shared global query (filters + propagates).
    ref.read(searchQueryProvider.notifier).state = value.trim();
    setState(() {});
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Keep the field aligned with the confirmed query when it changes
    // elsewhere (e.g. cleared/confirmed from another section). Done via
    // listen (not during build) to avoid mutating the controller in build.
    ref.listen<String>(searchQueryProvider, (prev, next) {
      if (_searchController.text != next) {
        _searchController.text = next;
        _searchController.selection =
            TextSelection.collapsed(offset: next.length);
        setState(() {});
      }
    });

    // Changing section discards any unconfirmed draft: reset the field to the
    // confirmed global query (so a typed-but-not-entered search doesn't leak
    // into the next section).
    ref.listen<String?>(selectedTypeProvider, (prev, next) {
      final confirmed = ref.read(searchQueryProvider);
      if (_searchController.text != confirmed) {
        _searchController.text = confirmed;
        _searchController.selection =
            TextSelection.collapsed(offset: confirmed.length);
        setState(() {});
      }
    });

    final selectedTypeId = ref.watch(selectedTypeProvider);
    final typesById = ref.watch(typeByIdProvider);
    final items = ref.watch(visibleContentProvider);
    final viewMode = ref.watch(settingsProvider).viewMode;
    final sortMode = ref.watch(sortModeProvider);
    final confirmedQuery = ref.watch(searchQueryProvider);

    final title = selectedTypeId == null
        ? 'Biblioteca'
        : (typesById[selectedTypeId]?.name ?? 'Contenido');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(title,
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
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}), // refresh clear icon
                      onSubmitted: _submitSearch,
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          tooltip: 'Buscar',
                          onPressed: () =>
                              _submitSearch(_searchController.text),
                        ),
                        hintText:
                            'Buscar por título o descripción (Enter para aplicar)…',
                        border: const OutlineInputBorder(),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                tooltip: 'Limpiar',
                                onPressed: _clearSearch,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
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
        Expanded(
          child: items.isEmpty
              ? _EmptyContent(
                  hasSearch: confirmedQuery.isNotEmpty,
                  isLibrary: selectedTypeId == null,
                )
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
  final bool isLibrary;
  const _EmptyContent({required this.hasSearch, required this.isLibrary});

  @override
  Widget build(BuildContext context) {
    final emptyMessage = isLibrary
        ? 'Tu biblioteca está vacía.'
        : 'Aún no hay contenido de este tipo.';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(hasSearch ? Icons.search_off : Icons.inbox_outlined,
              size: 56, color: Colors.grey),
          const SizedBox(height: 12),
          Text(hasSearch ? 'Sin resultados para tu búsqueda.' : emptyMessage),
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
    // Respect the "confirm before delete" setting.
    if (!ref.read(settingsProvider).confirmBeforeDelete) {
      ref.read(contentListProvider.notifier).deleteItem(item.id);
      return;
    }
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
