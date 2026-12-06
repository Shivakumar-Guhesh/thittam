import 'package:flutter/material.dart';

class ProjectColorSpec {
  final String name;
  final Color accent;
  final Color onAccent;

  const ProjectColorSpec({
    required this.name,
    required this.accent,
    required this.onAccent,
  });
}

class WorkspaceConstants {
  // --- Application & Storage Metadata ---
  static const String appName = 'thittam';
  static const String appSubtitle = 'Local Workspace';
  static const String llmSchemaVersion = 'thittam.plan.v1';
  static const String defaultProjectPrefix = 'THM';

  // --- Local-First File System Layout ---
  static const String defaultFolderName = 'thittam-workspace';
  static const String projectsSubDir = 'projects';
  static const String settingsFileName = 'workspace_settings.json';
  static const String prefsStoragePathKey = 'thittam_storage_path';
  static const String prefsThemeModeKey = 'thittam_theme_mode';

  // --- Issue ID Generation ---
  static const int defaultStartingIssueNumber = 101;

  // --- Deterministic Curated Project Palette (Accent + Matching Text/Icon Color) ---
  static const List<ProjectColorSpec> projectPalette = [
    ProjectColorSpec(
      name: 'Indigo',
      accent: Color(0xFF4F46E5),
      onAccent: Color(0xFFEEF2FF),
    ),
    ProjectColorSpec(
      name: 'Emerald',
      accent: Color(0xFF059669),
      onAccent: Color(0xFFECFDF5),
    ),
    ProjectColorSpec(
      name: 'Rose',
      accent: Color(0xFFE11D48),
      onAccent: Color(0xFFFFF1F2),
    ),
    ProjectColorSpec(
      name: 'Cyan',
      accent: Color(0xFF0891B2),
      onAccent: Color(0xFFECFEFF),
    ),
    ProjectColorSpec(
      name: 'Violet',
      accent: Color(0xFF7C3AED),
      onAccent: Color(0xFFF5F3FF),
    ),
    ProjectColorSpec(
      name: 'Teal',
      accent: Color(0xFF0D9488),
      onAccent: Color(0xFFF0FDFA),
    ),
    ProjectColorSpec(
      name: 'Cobalt',
      accent: Color(0xFF2563EB),
      onAccent: Color(0xFFEFF6FF),
    ),
    ProjectColorSpec(
      name: 'Amber',
      accent: Color(0xFFD97706),
      onAccent: Color(0xFFFFFBEB),
    ),
  ];

  /// Stable FNV-1a hash on project identifier so the same project always gets
  /// the exact same color pair across restarts and synced devices.
  static ProjectColorSpec projectColorForSeed(String seed) {
    final normalized = seed.trim().toUpperCase();
    if (normalized.isEmpty) return projectPalette.first;

    var hash = 2166136261;
    for (final unit in normalized.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }
    return projectPalette[hash % projectPalette.length];
  }

  // --- Calendar Labels ---
  static const List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> weekdayShortNames = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
}
