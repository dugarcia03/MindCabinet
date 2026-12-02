import 'package:flutter/material.dart';

import 'package:mind_cabinet/features/home/widgets/content_pane.dart';
import 'package:mind_cabinet/features/home/widgets/sidebar.dart';

/// The single main screen. Left: sidebar (Biblioteca + types). Right: the
/// content pane, which shows all items ("Biblioteca") or one type.
///
/// Desktop-only layout. There is no mobile/narrow adaptation beyond keeping
/// the sidebar a comfortable fixed width on roomy desktop windows.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 280, child: Sidebar()),
            VerticalDivider(width: 1),
            Expanded(child: ContentPane()),
          ],
        ),
      ),
    );
  }
}
