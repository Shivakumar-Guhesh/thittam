import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repository_provider.dart';

final initialThemeModeProvider = Provider<ThemeMode>((ref) {
  return ThemeMode.dark;
});

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(initialThemeModeProvider);
  }

  void toggleTheme() {
    final currentMode = state;
    final ThemeMode nextMode;

    if (currentMode == ThemeMode.system) {
      final brightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      nextMode = (brightness == Brightness.dark)
          ? ThemeMode.light
          : ThemeMode.dark;
    } else {
      nextMode = (currentMode == ThemeMode.dark)
          ? ThemeMode.light
          : ThemeMode.dark;
    }

    state = nextMode;
    ref.read(settingsRepositoryProvider).saveThemeMode(nextMode);
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    ref.read(settingsRepositoryProvider).saveThemeMode(mode);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

final isDarkModeProvider = Provider<bool>((ref) {
  final themeMode = ref.watch(themeProvider);

  if (themeMode == ThemeMode.system) {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return brightness == Brightness.dark;
  }

  return themeMode == ThemeMode.dark;
});
