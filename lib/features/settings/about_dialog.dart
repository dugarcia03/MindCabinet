import 'package:flutter/material.dart';
import 'package:mind_cabinet/features/settings/sections/about_section.dart';

/// Lightweight "about" dialog (sidebar info button): just the essentials.
/// The dense info (project, tech, licenses, credits) lives in Settings.
void showAppAboutDialog(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.inventory_2_outlined,
                  size: 32, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text('MindCabinet',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            _InfoLine(label: 'Versión', value: kAppVersion),
            _InfoLine(label: 'Creador', value: kAppAuthor),
            _InfoLine(label: 'Fecha', value: kAppDate),
            const SizedBox(height: 12),
            Text(
              'Tu biblioteca personal para organizar contenido multimedia y '
              'referencias.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;
  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$label: ',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.outline)),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
