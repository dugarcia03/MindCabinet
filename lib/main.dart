import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'package:mind_cabinet/core/settings/app_settings.dart';
import 'package:mind_cabinet/core/theme/app_theme.dart';
import 'package:mind_cabinet/core/window/window_service.dart';
import 'package:mind_cabinet/data/repositories/content_repository.dart';
import 'package:mind_cabinet/data/repositories/type_repository.dart';
import 'package:mind_cabinet/features/home/home_screen.dart';
import 'package:mind_cabinet/models/content_item.dart';
import 'package:mind_cabinet/models/content_type.dart';
import 'package:mind_cabinet/providers/settings_provider.dart';

import 'hive_registrar.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapters();

  await Hive.openBox<ContentType>(TypeRepository.boxName);
  await Hive.openBox<ContentItem>(ContentRepository.boxName);
  await Hive.openBox(SettingsNotifier.boxName);

  // Restore/remember window bounds (desktop only; safe no-op otherwise).
  await WindowService.instance.init();

  runApp(
    const ProviderScope(
      child: MindCabinetApp(),
    ),
  );
}

class MindCabinetApp extends ConsumerWidget {
  const MindCabinetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final scale = settings.fontSize.scale;
    final density = settings.density.visualDensity;
    return MaterialApp(
      title: 'MindCabinet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(settings.lightSeed,
          textScale: scale, density: density),
      darkTheme: AppTheme.dark(settings.darkSeed,
          textScale: scale, density: density),
      themeMode: settings.themeMode,
      home: const HomeScreen(),
    );
  }
}
