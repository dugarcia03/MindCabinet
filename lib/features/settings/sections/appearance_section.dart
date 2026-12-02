import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/features/settings/settings_screen.dart';
import 'package:mind_cabinet/features/settings/widgets/color_picker_row.dart';
import 'package:mind_cabinet/features/types/type_form_dialog.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

/// Appearance settings: theme mode, accent color, font size, density,
/// default view, default sort, and category management.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SettingsSectionScaffold(
      title: 'Apariencia',
      subtitle: 'Controla cómo se visualiza la aplicación.',
      children: [
        // Theme mode
        SettingsGroup(
          label: 'Tema',
          children: [
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('Sistema'),
                  icon: Icon(Icons.brightness_auto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Claro'),
                  icon: Icon(Icons.light_mode),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Oscuro'),
                  icon: Icon(Icons.dark_mode),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => notifier.setThemeMode(s.first),
            ),
          ],
        ),

        // Accent color
        SettingsGroup(
          label: 'Color de acento',
          children: [
            ColorPickerRow(
              label: 'Color del tema claro',
              color: settings.lightSeed,
              onPick: notifier.setLightSeed,
            ),
            ColorPickerRow(
              label: 'Color del tema oscuro',
              color: settings.darkSeed,
              onPick: notifier.setDarkSeed,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: notifier.resetSeeds,
                icon: const Icon(Icons.restore, size: 18),
                label: const Text('Restaurar colores por defecto'),
              ),
            ),
          ],
        ),

        // Font size
        SettingsGroup(
          label: 'Tamaño de fuente',
          children: [
            SegmentedButton<FontSize>(
              segments: [
                for (final f in FontSize.values)
                  ButtonSegment(value: f, label: Text(f.label)),
              ],
              selected: {settings.fontSize},
              onSelectionChanged: (s) => notifier.setFontSize(s.first),
            ),
          ],
        ),

        // Density
        SettingsGroup(
          label: 'Densidad de visualización',
          children: [
            SegmentedButton<DisplayDensity>(
              segments: [
                for (final d in DisplayDensity.values)
                  ButtonSegment(value: d, label: Text(d.label)),
              ],
              selected: {settings.density},
              onSelectionChanged: (s) => notifier.setDensity(s.first),
            ),
          ],
        ),

        // Default view
        SettingsGroup(
          label: 'Vista predeterminada',
          children: [
            SegmentedButton<ViewMode>(
              segments: const [
                ButtonSegment(
                  value: ViewMode.grid,
                  label: Text('Cuadrícula'),
                  icon: Icon(Icons.grid_view),
                ),
                ButtonSegment(
                  value: ViewMode.list,
                  label: Text('Lista'),
                  icon: Icon(Icons.view_list),
                ),
              ],
              selected: {settings.viewMode},
              onSelectionChanged: (s) => notifier.setViewMode(s.first),
            ),
          ],
        ),

        // Default sort
        SettingsGroup(
          label: 'Orden predeterminado',
          children: [
            DropdownButtonFormField<SortMode>(
              initialValue: settings.defaultSort,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final m in SortMode.values)
                  DropdownMenuItem(value: m, child: Text(m.label)),
              ],
              onChanged: (v) {
                if (v != null) {
                  notifier.setDefaultSort(v);
                  // Apply immediately as the active sort too.
                  ref.read(sortModeProvider.notifier).state = v;
                }
              },
            ),
          ],
        ),

        // Manage categories
        SettingsGroup(
          label: 'Administrar categorías',
          children: [_CategoryManager()],
        ),
      ],
    );
  }
}

class _CategoryManager extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(typeListProvider);
    final counts = ref.watch(countByTypeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (types.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Aún no has creado categorías.'),
          )
        else
          ...types.map((t) {
            final count = counts[t.id] ?? 0;
            return Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                leading: Icon(iconFromCodePoint(t.iconCodePoint)),
                title: Text(t.name),
                subtitle: Text('$count elemento(s)'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Editar',
                      onPressed: () =>
                          TypeFormDialog.show(context, typeToEdit: t),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: count > 0
                          ? 'Solo se pueden eliminar categorías vacías'
                          : 'Eliminar',
                      onPressed: count > 0
                          ? null
                          : () => _confirmDelete(context, ref, t.id, t.name),
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => TypeFormDialog.show(context),
          icon: const Icon(Icons.add),
          label: const Text('Nueva categoría'),
        ),
      ],
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar categoría?'),
        content: Text('Se eliminará la categoría "$name".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (ref.read(selectedTypeProvider) == id) {
                ref.read(selectedTypeProvider.notifier).state = null;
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
