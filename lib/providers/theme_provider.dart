import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repository_provider.dart';

final initialThemeModeProvider = Provider<ThemeMode>((ref) {
  return ThemeMode.system;
});

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(initialThemeModeProvider);
  }

  /// Cycles through Follow System -> Light -> Dark -> Follow System.
  void toggleTheme() {
    final ThemeMode nextMode = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };

    state = nextMode;
    ref.read(settingsRepositoryProvider).saveThemeMode(nextMode);
  }

  void setThemeMode(ThemeMode mode) {
    if (state == mode) return;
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
