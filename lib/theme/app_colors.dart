import 'package:flutter/material.dart';

class AppColors {
  // --- Brand Colors (HTML prototype: #F6E820 + #111113 ink) ---
  // static const Color primary = Color(0xFFF6E820);

  // static const Color primaryHover = Color(0xFFE6D810);
  // static const Color onPrimary = Color(0xFF111113);

  static const Color primary = Color(0xFF734226); // Roasted Walnut
  static const Color primaryHover = Color(0xFF5E341D); // Dark Espresso
  static const Color onPrimary = Color(0xFFFFFFFF);

  // --- Uniform Outline / Border Tokens (shared across Light & Dark) ---
  static const Color uniformBorder = Color(
    0x4782848E,
  ); // rgba(130, 132, 142, 0.28)
  static const Color uniformBorderHover = Color(
    0x8582848E,
  ); // rgba(130, 132, 142, 0.52)
  static const Color uniformFocusRing = Color(
    0x3882848E,
  ); // rgba(130, 132, 142, 0.22)

  // --- Dark Theme Surfaces & Text ---
  static const Color darkCanvas = Color(0xFF111114);
  static const Color darkSurface = Color(0xFF17171B);
  static const Color darkElevated = Color(0xFF1E1E24);
  static const Color darkSubtle = Color(0xFF26262E);

  static const Color textPrimaryDark = Color(0xFFF3F4F6);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textMutedDark = Color(0xFF6B7280);

  // --- Light Theme Surfaces & Text ---
  static const Color lightCanvas = Color(0xFFF6F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFF0F1F4);
  static const Color lightSubtle = Color(0xFFE5E7EB);

  static const Color textPrimaryLight = Color(0xFF121316);
  static const Color textSecondaryLight = Color(0xFF4B505E);
  static const Color textMutedLight = Color(0xFF757A8A);

  // --- Jira-Inspired Issue Type Icon Colors ---
  static const Color typeEpic = Color(0xFF904EE2);
  static const Color typeStory = Color(0xFF22A06B);
  static const Color typeTask = Color(0xFF1868DB);
  static const Color typeSubtask = Color(0xFF00A3BF);

  // --- Issue Type Badge Tokens (Light / Dark) ---
  static const Color tierEpicBgLight = Color(0x24904EE2);
  static const Color tierEpicFgLight = Color(0xFF7C3AED);
  static const Color tierEpicBorderLight = Color(0x57904EE2);
  static const Color tierEpicBgDark = Color(0x33904EE2);
  static const Color tierEpicFgDark = Color(0xFFC49BFF);
  static const Color tierEpicBorderDark = Color(0x6B904EE2);

  static const Color tierStoryBgLight = Color(0x2422A06B);
  static const Color tierStoryFgLight = Color(0xFF15803D);
  static const Color tierStoryBorderLight = Color(0x5722A06B);
  static const Color tierStoryBgDark = Color(0x3322A06B);
  static const Color tierStoryFgDark = Color(0xFF57D9A3);
  static const Color tierStoryBorderDark = Color(0x6B22A06B);

  static const Color tierTaskBgLight = Color(0x241868DB);
  static const Color tierTaskFgLight = Color(0xFF1D4ED8);
  static const Color tierTaskBorderLight = Color(0x571868DB);
  static const Color tierTaskBgDark = Color(0x381868DB);
  static const Color tierTaskFgDark = Color(0xFF7AB6FF);
  static const Color tierTaskBorderDark = Color(0x701868DB);

  static const Color tierSubtaskBgLight = Color(0x2400A3BF);
  static const Color tierSubtaskFgLight = Color(0xFF0E7490);
  static const Color tierSubtaskBorderLight = Color(0x5700A3BF);
  static const Color tierSubtaskBgDark = Color(0x3300A3BF);
  static const Color tierSubtaskFgDark = Color(0xFF67E8F9);
  static const Color tierSubtaskBorderDark = Color(0x6B00A3BF);

  // --- Board Column & Status Pill Accents ---
  static const Color statusBacklog = Color(0xFF64748B);
  static const Color statusTodo = Color(0xFF3B82F6);
  static const Color statusInProgress = Color(0xFF6366F1);
  static const Color statusReview = Color(0xFFA855F7);
  static const Color statusDone = Color(0xFF10B981);

  // Status Pill Light / Dark Foreground & Background
  static const Color statusBacklogBgLight = Color(0x2464748B);
  static const Color statusBacklogFgLight = Color(0xFF475569);
  static const Color statusBacklogBgDark = Color(0x2994A3B8);
  static const Color statusBacklogFgDark = Color(0xFFCBD5E1);

  static const Color statusTodoBgLight = Color(0x243B82F6);
  static const Color statusTodoFgLight = Color(0xFF1D4ED8);
  static const Color statusTodoBgDark = Color(0x2960A5FA);
  static const Color statusTodoFgDark = Color(0xFF93C5FD);

  static const Color statusInProgressBgLight = Color(0x266366F1);
  static const Color statusInProgressFgLight = Color(0xFF4338CA);
  static const Color statusInProgressBgDark = Color(0x2E818CF8);
  static const Color statusInProgressFgDark = Color(0xFFA5B4FC);

  static const Color statusReviewBgLight = Color(0x24A855F7);
  static const Color statusReviewFgLight = Color(0xFF7E22CE);
  static const Color statusReviewBgDark = Color(0x29C084FC);
  static const Color statusReviewFgDark = Color(0xFFD8B4FE);

  static const Color statusDoneBgLight = Color(0x2610B981);
  static const Color statusDoneFgLight = Color(0xFF047857);
  static const Color statusDoneBgDark = Color(0x2E34D399);
  static const Color statusDoneFgDark = Color(0xFF6EE7B7);

  // --- Priority Arrow Colors ---
  static const Color priorityHighest = Color(0xFFEF4444);
  static const Color priorityHigh = Color(0xFFF97316);
  static const Color priorityMedium = Color(0xFF0EA5E9);
  static const Color priorityLow = Color(0xFF10B981);
  static const Color priorityLowest = Color(0xFF64748B);

  // --- Categorical Project Palette (Non-Yellow) ---
  static const List<Color> projectPalette = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF10B981), // Emerald
    Color(0xFFF43F5E), // Rose
    Color(0xFF06B6D4), // Cyan
    Color(0xFF8B5CF6), // Violet
    Color(0xFF14B8A6), // Teal
  ];

  // --- Semantic: Error & Success ---
  static const Color lightError = Color(0xFFDC2626);
  static const Color lightErrorContainer = Color(0xFFFEF2F2);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkErrorContainer = Color(0xFF280D11);
  static const Color onErrorLight = Colors.white;
  static const Color onErrorDark = Color(0xFF450A0A);

  static const Color lightSuccess = Color(0xFF047857);
  static const Color lightSuccessContainer = Color(0xFFECFDF5);
  static const Color darkSuccess = Color(0xFF34D399);
  static const Color darkSuccessContainer = Color(0xFF062016);

  // --- Interaction Overlays ---
  static const Color splashLight = Color(0x0D000000);
  static const Color splashDark = Color(0x0DFFFFFF);
  static const Color modalBackdrop = Color(0x80000000);
}
