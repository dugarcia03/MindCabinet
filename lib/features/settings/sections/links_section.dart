import 'package:flutter/material.dart';

import 'package:mind_cabinet/features/settings/settings_screen.dart';

/// Placeholder — implemented in a later phase (Fase 3).
class LinksSection extends StatelessWidget {
  const LinksSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsSectionScaffold(
      title: 'Enlaces y reproducción',
      subtitle: 'Controla el comportamiento de los enlaces asociados.',
      children: [
        Card(
          child: ListTile(
            leading: Icon(Icons.construction_outlined),
            title: Text('En construcción'),
            subtitle: Text('Confirmar antes de abrir y abrir/copiar al '
                'seleccionar un enlace llegarán en la siguiente etapa.'),
          ),
        ),
      ],
    );
  }
}
