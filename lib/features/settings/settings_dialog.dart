import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';

/// Settings dialog. Currently: default view mode (persisted).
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
    return AlertDialog(
      title: const Text('Ajustes'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vista por defecto',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            RadioGroup<ViewMode>(
              groupValue: settings.viewMode,
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).setViewMode(value);
                }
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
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
