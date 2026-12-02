import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';

/// Settings dialog: default view, theme mode, and per-theme seed colors.
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return AlertDialog(
      title: const Text('Ajustes'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== Appearance / theme mode =====
              _SectionHeader('Apariencia'),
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
              const SizedBox(height: 20),

              // ===== Theme colors =====
              _SectionHeader('Color del tema'),
              _ColorRow(
                label: 'Color del tema claro',
                color: settings.lightSeed,
                onPick: (c) => notifier.setLightSeed(c),
              ),
              const SizedBox(height: 8),
              _ColorRow(
                label: 'Color del tema oscuro',
                color: settings.darkSeed,
                onPick: (c) => notifier.setDarkSeed(c),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: notifier.resetSeeds,
                  icon: const Icon(Icons.restore, size: 18),
                  label: const Text('Restaurar colores por defecto'),
                ),
              ),
              const Divider(height: 24),

              // ===== Default view =====
              _SectionHeader('Vista por defecto'),
              RadioGroup<ViewMode>(
                groupValue: settings.viewMode,
                onChanged: (value) {
                  if (value != null) notifier.setViewMode(value);
                },
                child: const Column(
                  children: [
                    RadioListTile<ViewMode>(
                      title: Text('Cuadrícula'),
                      value: ViewMode.grid,
                    ),
                    RadioListTile<ViewMode>(
                      title: Text('Lista'),
                      value: ViewMode.list,
                    ),
                  ],
                ),
              ),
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
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

/// A row showing the current seed color with a swatch that opens the picker.
class _ColorRow extends StatelessWidget {
  final String label;
  final Color color;
  final ValueChanged<Color> onPick;

  const _ColorRow({
    required this.label,
    required this.color,
    required this.onPick,
  });

  Future<void> _openPicker(BuildContext context) async {
    Color temp = color;
    final chosen = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(label),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: color,
            onColorChanged: (c) => temp = c,
            enableAlpha: false,
            labelTypes: const [],
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, temp),
            child: const Text('Elegir'),
          ),
        ],
      ),
    );
    if (chosen != null) onPick(chosen);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _openPicker(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            const Icon(Icons.edit_outlined, size: 18),
          ],
        ),
      ),
    );
  }
}

void showAppAboutDialog(BuildContext context) {
  showAboutDialog(
    context: context,
    applicationName: 'MindCabinet',
    applicationVersion: '1.0.0',
    children: const [
      Padding(
        padding: EdgeInsets.only(top: 16),
        child: Text(
          'Tu biblioteca personal para organizar contenido multimedia y referencias.',
        ),
      ),
    ],
  );
}
