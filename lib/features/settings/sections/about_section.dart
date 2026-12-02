import 'package:flutter/material.dart';

import 'package:mind_cabinet/features/settings/settings_screen.dart';

/// App metadata shown across the About views. Edit here to update everywhere.
const String kAppVersion = '1.0.0';
const String kAppAuthor = 'Duvs';
const String kAppDate = 'Diciembre 2026';

/// About the application: name, version, project info, licenses, credits.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SettingsSectionScaffold(
      title: 'Acerca de',
      subtitle: 'Información general de la aplicación.',
      children: [
        SettingsGroup(
          label: 'Aplicación',
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.inventory_2_outlined,
                      color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MindCabinet',
                        style: Theme.of(context).textTheme.titleLarge),
                    Text('Versión $kAppVersion',
                        style: Theme.of(context).textTheme.bodyMedium),
                    Text('Creado por $kAppAuthor · $kAppDate',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ],
            ),
          ],
        ),
        SettingsGroup(
          label: 'Información del proyecto',
          children: [
            const Text(
              'MindCabinet es un gestor personal de escritorio para organizar '
              'contenido multimedia y referencias (películas, series, música, '
              'libros, podcasts y más). Los datos se guardan localmente con '
              'Hive; no depende de servidores externos.',
            ),
          ],
        ),
        SettingsGroup(
          label: 'Legal y créditos',
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Licencias de dependencias'),
                    subtitle:
                        const Text('Ver licencias de código abierto usadas'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'MindCabinet',
                      applicationVersion: kAppVersion,
                    ),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.people_outline),
                    title: Text('Créditos'),
                    subtitle: Text(
                        'Desarrollado con Flutter. Construido sobre la '
                        'arquitectura de referencia del proyecto meal_planner.'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
