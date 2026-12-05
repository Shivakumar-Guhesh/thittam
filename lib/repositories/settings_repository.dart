import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/workspace_constants.dart';
import '../models/workspace_settings.dart';
import 'local_file_storage.dart';

class SettingsRepository {
  final LocalFileStorage _storage;

  SettingsRepository(this._storage);

  String _join(String a, String b) {
    final sep = Platform.pathSeparator;
    return a.endsWith(sep) ? '$a$b' : '$a$sep$b';
  }

  Future<String> resolveDefaultStoragePath() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return _join(docsDir.path, WorkspaceConstants.defaultFolderName);
  }

  Future<WorkspaceSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final fallbackPath = await resolveDefaultStoragePath();
    final savedPath =
        prefs.getString(WorkspaceConstants.prefsStoragePathKey) ?? fallbackPath;

    await _storage.ensureDirectory(savedPath);
    final settingsFilePath = _join(
      savedPath,
      WorkspaceConstants.settingsFileName,
    );

    final json = await _storage.readJsonFile(settingsFilePath);
    if (json == null) {
      final defaults = WorkspaceSettings.defaults(savedPath);
      await saveSettings(defaults);
      return defaults;
    }

    return WorkspaceSettings.fromJson(json, fallbackStoragePath: savedPath);
  }

  Future<void> saveSettings(WorkspaceSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      WorkspaceConstants.prefsStoragePathKey,
      settings.storagePath,
    );

    await _storage.ensureDirectory(settings.storagePath);
    final settingsFilePath = _join(
      settings.storagePath,
      WorkspaceConstants.settingsFileName,
    );
    await _storage.writeJsonAtomically(settingsFilePath, settings.toJson());
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(WorkspaceConstants.prefsThemeModeKey);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark; // Matches HTML prototype default
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(WorkspaceConstants.prefsThemeModeKey, mode.name);
  }
}
