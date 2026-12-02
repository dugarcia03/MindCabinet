import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/features/settings/about_dialog.dart';
import 'package:mind_cabinet/features/settings/settings_screen.dart';
import 'package:mind_cabinet/features/types/type_form_dialog.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// Left sidebar: "Biblioteca" entry, then user types with counts, then
/// "Nuevo tipo" and footer actions (theme toggle / Ajustes / Acerca de).
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(typeListProvider);
    final counts = ref.watch(countByTypeProvider);
    final selected = ref.watch(selectedTypeProvider);
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Row(
              children: [
                Icon(Icons.inventory_2_outlined, color: scheme.primary),
                const SizedBox(width: 10),
                Text(
                  'MindCabinet',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Scrollable list of destinations
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // Library entry (all items).
                _SidebarTile(
                  icon: Icons.local_library_outlined,
                  label: 'Biblioteca',
                  selected: selected == null,
                  onTap: () =>
                      ref.read(selectedTypeProvider.notifier).select(null),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text('TIPOS', style: TextStyle(fontSize: 12)),
                ),
                if (types.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'Aún no hay tipos.\nCrea el primero abajo.',
                      style: TextStyle(fontSize: 13),
                    ),
                  )
                else
                  ...types.map((t) => _SidebarTile(
                        icon: iconFromCodePoint(t.iconCodePoint),
                        label: t.name,
                        count: counts[t.id] ?? 0,
                        selected: selected == t.id,
                        onTap: () => ref
                            .read(selectedTypeProvider.notifier)
                            .select(t.id),
                        onEdit: () =>
                            TypeFormDialog.show(context, typeToEdit: t),
                        onDelete: () => _tryDeleteType(context, ref, t.id,
                            t.name, counts[t.id] ?? 0),
                      )),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OutlinedButton.icon(
                    onPressed: () => TypeFormDialog.show(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Nuevo tipo'),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          // Footer actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => SettingsScreen.open(context),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Ajustes'),
                ),
                const Spacer(),
                Builder(
                  builder: (context) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return IconButton(
                      tooltip: isDark ? 'Modo claro' : 'Modo oscuro',
                      icon: Icon(isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined),
                      onPressed: () => ref
                          .read(settingsProvider.notifier)
                          .toggleLightDark(Theme.of(context).brightness),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Acerca de',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showAppAboutDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _tryDeleteType(BuildContext context, WidgetRef ref, String id,
      String name, int count) {
    if (count > 0) {
      // Rule: only empty types can be deleted.
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('No se puede eliminar'),
          content: Text(
            'El tipo "$name" tiene $count elemento(s). '
            'Elimina o reasigna su contenido antes de borrar el tipo.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar tipo?'),
        content: Text('Se eliminará el tipo "$name".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              // If the deleted type was selected, go back to Library.
              if (ref.read(selectedTypeProvider) == id) {
                ref.read(selectedTypeProvider.notifier).select(null);
              }
              ref.read(typeListProvider.notifier).deleteType(id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: selected ? scheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$count',
                        style: Theme.of(context).textTheme.labelSmall),
                  ),
                ],
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<String>(
                    tooltip: 'Opciones',
                    icon: const Icon(Icons.more_vert, size: 18),
                    onSelected: (value) {
                      if (value == 'edit') onEdit?.call();
                      if (value == 'delete') onDelete?.call();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
