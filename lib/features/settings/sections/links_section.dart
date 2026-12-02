import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/features/settings/settings_screen.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';

/// Links & playback: confirm-before-open and click behavior (open/copy).
class LinksSection extends ConsumerWidget {
  const LinksSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SettingsSectionScaffold(
      title: 'Enlaces y reproducción',
      subtitle: 'Controla el comportamiento de los enlaces asociados.',
      children: [
        SettingsGroup(
          label: 'Al seleccionar un enlace',
          children: [
            SegmentedButton<LinkAction>(
              segments: [
                for (final a in LinkAction.values)
                  ButtonSegment(
                    value: a,
                    label: Text(a == LinkAction.open ? 'Abrir' : 'Copiar'),
                    icon: Icon(a == LinkAction.open
                        ? Icons.open_in_new
                        : Icons.copy),
                  ),
              ],
              selected: {settings.linkAction},
              onSelectionChanged: (s) => notifier.setLinkAction(s.first),
            ),
            const SizedBox(height: 8),
            Text(
              settings.linkAction == LinkAction.open
                  ? 'Al tocar un enlace se abrirá en el navegador predeterminado.'
                  : 'Al tocar un enlace se copiará su dirección al portapapeles.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        SettingsGroup(
          label: 'Confirmación',
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Confirmar antes de abrir enlaces externos'),
              subtitle: const Text(
                  'Muestra un aviso con la dirección antes de abrirla.'),
              value: settings.confirmBeforeOpenLink,
              onChanged: settings.linkAction == LinkAction.open
                  ? notifier.setConfirmBeforeOpenLink
                  : null, // only relevant when the action is "open"
            ),
            if (settings.linkAction == LinkAction.copy)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Solo aplica cuando la acción al seleccionar es "Abrir".',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
