import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/window/window_service.dart';
import 'package:mind_cabinet/features/settings/settings_screen.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';

/// Desktop behavior: remember window, start on last section, confirm delete.
class DesktopSection extends ConsumerWidget {
  const DesktopSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SettingsSectionScaffold(
      title: 'Comportamiento de escritorio',
      subtitle: 'Ajusta la experiencia de uso.',
      children: [
        SettingsGroup(
          label: 'Ventana',
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Recordar tamaño y posición de la ventana'),
              subtitle: const Text(
                  'Al abrir la app, restaura cómo dejaste la ventana.'),
              value: settings.rememberWindow,
              onChanged: (v) {
                notifier.setRememberWindow(v);
                WindowService.instance.setEnabled(v);
              },
            ),
          ],
        ),
        SettingsGroup(
          label: 'Inicio',
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Iniciar en la última sección visitada'),
              subtitle: const Text(
                  'Abre en la sección donde estabas; si no, en Biblioteca.'),
              value: settings.startOnLastSection,
              onChanged: notifier.setStartOnLastSection,
            ),
          ],
        ),
        SettingsGroup(
          label: 'Eliminación',
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Confirmar antes de eliminar contenido'),
              subtitle: const Text(
                  'Pide confirmación al borrar un elemento.'),
              value: settings.confirmBeforeDelete,
              onChanged: notifier.setConfirmBeforeDelete,
            ),
          ],
        ),
      ],
    );
  }
}
