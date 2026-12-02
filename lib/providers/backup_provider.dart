import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mind_cabinet/data/backup_service.dart';
import 'package:mind_cabinet/providers/content_providers.dart';
import 'package:mind_cabinet/providers/type_providers.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
    ref.read(contentRepositoryProvider),
    ref.read(typeRepositoryProvider),
  );
});
