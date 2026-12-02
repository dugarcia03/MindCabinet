import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';

/// Handles a tap on a related link, honoring the user's settings:
///  - [LinkAction.copy] copies the URL to the clipboard,
///  - [LinkAction.open] opens it in the default browser, asking for
///    confirmation first when [AppSettings.confirmBeforeOpenLink] is on.
Future<void> handleLinkTap(
  BuildContext context,
  WidgetRef ref,
  String url,
) async {
  final settings = ref.read(settingsProvider);

  if (settings.linkAction == LinkAction.copy) {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enlace copiado al portapapeles.')),
      );
    }
    return;
  }

  // Open behavior.
  if (settings.confirmBeforeOpenLink) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Abrir enlace externo?'),
        content: Text('Se abrirá en tu navegador:\n\n$url'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Abrir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }

  await _open(context, url);
}

Future<void> _open(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No se pudo abrir: $url')),
    );
  }
}
