import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/workspace_provider.dart';
import 'repositories/local_file_storage.dart';
import 'repositories/project_repository.dart';
import 'repositories/settings_repository.dart';
import 'screens/shell/app_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalFileStorage();
  final settingsRepo = SettingsRepository(storage);
  final projectRepo = ProjectRepository(storage);

  final savedThemeMode = await settingsRepo.loadThemeMode();
  final settings = await settingsRepo.loadSettings();
  final bundles = await projectRepo.loadWorkspaceProjects(settings.storagePath);

  runApp(
    ProviderScope(
      overrides: [
        initialThemeModeProvider.overrideWithValue(savedThemeMode),
        initialSettingsProvider.overrideWithValue(settings),
        initialBundlesProvider.overrideWithValue(bundles),
      ],
      child: const ThittamApp(),
    ),
  );
}

class ThittamApp extends ConsumerWidget {
  const ThittamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'thittam — Project Management',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      home: const AppShell(),
    );
  }
}
