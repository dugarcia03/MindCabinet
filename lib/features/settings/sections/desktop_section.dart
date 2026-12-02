import 'package:flutter/material.dart';

import 'package:mind_cabinet/features/settings/settings_screen.dart';

/// Placeholder — implemented in a later phase (Fase 4).
class DesktopSection extends StatelessWidget {
  const DesktopSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsSectionScaffold(
      title: 'Comportamiento de escritorio',
      subtitle: 'Ajusta la experiencia de uso.',
      children: [
        Card(
          child: ListTile(
            leading: Icon(Icons.construction_outlined),
            title: Text('En construcción'),
            subtitle: Text('Recordar ventana, iniciar en la última sección y '
                'confirmación antes de eliminar llegarán en la siguiente etapa.'),
          ),
        ),
      ],
    );
  }
}
