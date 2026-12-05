import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/local_file_storage.dart';
import '../repositories/project_repository.dart';
import '../repositories/settings_repository.dart';

final localFileStorageProvider = Provider<LocalFileStorage>((ref) {
  return LocalFileStorage();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(localFileStorageProvider));
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository(ref.watch(localFileStorageProvider));
});
