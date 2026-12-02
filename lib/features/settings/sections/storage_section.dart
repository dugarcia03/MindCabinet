import 'package:flutter/material.dart';

import 'package:mind_cabinet/features/settings/settings_screen.dart';

/// Placeholder — implemented in a later phase (Fase 2).
class StorageSection extends StatelessWidget {
  const StorageSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsSectionScaffold(
      title: 'Almacenamiento y datos',
      subtitle: 'Administra la información guardada localmente.',
      children: [_ComingSoon()],
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: const ListTile(
        leading: Icon(Icons.construction_outlined),
        title: Text('En construcción'),
        subtitle: Text('Ubicación, exportar/importar, copias de seguridad '
            'y estadísticas llegarán en la siguiente etapa.'),
      ),
    );
  }
}
