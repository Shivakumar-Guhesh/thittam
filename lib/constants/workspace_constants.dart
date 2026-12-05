import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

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
  static const int maxProjectKeyLength = 5;

  // --- Project Accent Color Swatches (Name + Hex/Color) ---
  static const List<({String name, Color color})> projectSwatches = [
    (name: 'Indigo', color: Color(0xFF6366F1)),
    (name: 'Emerald', color: Color(0xFF10B981)),
    (name: 'Rose', color: Color(0xFFF43F5E)),
    (name: 'Cyan', color: Color(0xFF06B6D4)),
    (name: 'Violet', color: Color(0xFF8B5CF6)),
    (name: 'Teal', color: Color(0xFF14B8A6)),
  ];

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

  // --- Helper: Color Hex Serialization ---
  static String colorToHex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static Color hexToColor(
    String? hex, {
    Color fallback = const Color(0xFF6366F1),
  }) {
    if (hex == null || hex.isEmpty) return fallback;
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return AppColors.projectPalette.first;
  }
}
