import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/features/content/content_detail_dialog.dart';
import 'package:mind_cabinet/features/content/content_form_dialog.dart';
import 'package:mind_cabinet/features/content/widgets/content_image.dart';
import 'package:mind_cabinet/features/types/type_form_dialog.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// Default landing view (no type selected): overview of the library.
/// Shows totals, a count per type, and the most recently added items.
class SummaryPane extends ConsumerWidget {
  const SummaryPane({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(typeListProvider);
    final items = ref.watch(contentListProvider);
    final counts = ref.watch(countByTypeProvider);

    // First-run empty state.
    if (types.isEmpty && items.isEmpty) {
      return _FirstRun(
        onCreateType: () => TypeFormDialog.show(context),
      );
    }

    final recent = [...items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final recentTop = recent.take(6).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Resumen', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text('Tu biblioteca de contenido y referencias',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),

        // Totals
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _StatCard(
              label: 'Elementos',
              value: '${items.length}',
              icon: Icons.collections_bookmark,
            ),
            _StatCard(
              label: 'Tipos',
              value: '${types.length}',
              icon: Icons.category_outlined,
            ),
            _StatCard(
              label: 'Enlaces',
              value: '${items.fold<int>(0, (sum, i) => sum + i.links.length)}',
              icon: Icons.link,
            ),
          ],
        ),
        const SizedBox(height: 32),

        // Per-type breakdown
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Contenido por tipo',
                style: Theme.of(context).textTheme.titleLarge),
            TextButton.icon(
              onPressed: () => TypeFormDialog.show(context),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo tipo'),
            ),
          ],
        ),
        const Divider(),
        if (types.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Aún no has creado tipos.'),
          )
        else
          ...types.map((t) => ListTile(
                leading: Icon(iconFromCodePoint(t.iconCodePoint)),
                title: Text(t.name),
                trailing: Text('${counts[t.id] ?? 0}',
                    style: Theme.of(context).textTheme.titleMedium),
                onTap: () =>
                    ref.read(selectedTypeProvider.notifier).state = t.id,
              )),
        const SizedBox(height: 32),

        // Recently added
        Text('Añadidos recientemente',
            style: Theme.of(context).textTheme.titleLarge),
        const Divider(),
        const SizedBox(height: 8),
        if (recentTop.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                const Text('Todavía no hay contenido. '),
                if (types.isNotEmpty)
                  TextButton(
                    onPressed: () => ContentFormDialog.show(context),
                    child: const Text('Añadir contenido'),
                  ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: recentTop.map((item) {
              final type =
                  types.where((t) => t.id == item.typeId).firstOrNull;
              return SizedBox(
                width: 220,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => ContentDetailDialog.show(context, item.id),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: ContentImage(
                            item: item,
                            placeholderIcon:
                                iconFromCodePoint(type?.iconCodePoint),
                            width: double.infinity,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                type?.name ?? '',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primaryContainer,
                  ),
                  child: Icon(icon, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(value,
                        style: Theme.of(context).textTheme.headlineMedium),
                    Text(label, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ],
            ),
          ),
          // Accent bar at the bottom, like the mockup.
          Container(height: 6, color: scheme.primary),
        ],
      ),
    );
  }
}

class _FirstRun extends StatelessWidget {
  final VoidCallback onCreateType;
  const _FirstRun({required this.onCreateType});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('Bienvenido a MindCabinet',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text(
              'Organiza películas, series, música, libros, podcasts y cualquier '
              'referencia que quieras recordar.\n\n'
              'Empieza creando tu primer tipo de contenido.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreateType,
              icon: const Icon(Icons.add),
              label: const Text('Crear primer tipo'),
            ),
          ],
        ),
      ),
    );
  }
}
