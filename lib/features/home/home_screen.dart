import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/features/home/widgets/content_pane.dart';
import 'package:mind_cabinet/features/home/widgets/sidebar.dart';
import 'package:mind_cabinet/features/home/widgets/summary_pane.dart';
import 'package:mind_cabinet/providers/content_providers.dart';

/// The single main screen. Left: type sidebar. Right: summary or content.
///
/// Desktop-only layout. There is no mobile/narrow adaptation beyond keeping
/// the sidebar a comfortable fixed width on roomy desktop windows.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedTypeProvider);

    return Scaffold(
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: 280, child: Sidebar()),
            const VerticalDivider(width: 1),
            // Summary when no type selected; otherwise the content pane.
            Expanded(
              child: selectedType == null
                  ? const SummaryPane()
                  : const ContentPane(),
            ),
          ],
        ),
      ),
    );
  }
}
