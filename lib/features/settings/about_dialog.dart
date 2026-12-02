import 'package:flutter/material.dart';
import 'package:mind_cabinet/features/settings/sections/about_section.dart';

/// Quick "about" dialog used by the sidebar info button.
void showAppAboutDialog(BuildContext context) {
  showAboutDialog(
    context: context,
    applicationName: 'MindCabinet',
    applicationVersion: kAppVersion,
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
