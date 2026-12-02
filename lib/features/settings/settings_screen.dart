import 'package:flutter/material.dart';

import 'package:mind_cabinet/features/settings/sections/about_section.dart';
import 'package:mind_cabinet/features/settings/sections/appearance_section.dart';
import 'package:mind_cabinet/features/settings/sections/desktop_section.dart';
import 'package:mind_cabinet/features/settings/sections/links_section.dart';
import 'package:mind_cabinet/features/settings/sections/storage_section.dart';

/// Full-screen settings with a section list on the left and the selected
/// section's content on the right. Desktop-oriented layout.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selected = 0;

  static const _sections = <(_SectionMeta, Widget)>[
    (_SectionMeta('Apariencia', Icons.palette_outlined), AppearanceSection()),
    (
      _SectionMeta('Almacenamiento y datos', Icons.storage_outlined),
      StorageSection()
    ),
    (_SectionMeta('Enlaces y reproducción', Icons.link), LinksSection()),
    (
      _SectionMeta('Comportamiento de escritorio', Icons.desktop_windows_outlined),
      DesktopSection()
    ),
    (_SectionMeta('Acerca de', Icons.info_outline), AboutSection()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 260,
            child: Container(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _sections.length,
                itemBuilder: (context, i) {
                  final meta = _sections[i].$1;
                  final selected = i == _selected;
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Material(
                      color: selected
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child: ListTile(
                        leading: Icon(meta.icon),
                        title: Text(meta.title),
                        selected: selected,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        onTap: () => setState(() => _selected = i),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _sections[_selected].$2,
          ),
        ],
      ),
    );
  }
}

class _SectionMeta {
  final String title;
  final IconData icon;
  const _SectionMeta(this.title, this.icon);
}

/// Shared scaffold for a settings section: title + scrollable content.
class SettingsSectionScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const SettingsSectionScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
        ],
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}

/// A labeled group inside a section.
class SettingsGroup extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const SettingsGroup({super.key, required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }
}
