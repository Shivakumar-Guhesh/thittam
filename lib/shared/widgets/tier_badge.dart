import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_typography.dart';
import 'issue_type_icon.dart';

class TierBadge extends StatelessWidget {
  final IssueType type;

  const TierBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color bg, Color fg, Color border) = switch (type) {
      IssueType.epic =>
        isDark
            ? (
                AppColors.tierEpicBgDark,
                AppColors.tierEpicFgDark,
                AppColors.tierEpicBorderDark,
              )
            : (
                AppColors.tierEpicBgLight,
                AppColors.tierEpicFgLight,
                AppColors.tierEpicBorderLight,
              ),
      IssueType.story =>
        isDark
            ? (
                AppColors.tierStoryBgDark,
                AppColors.tierStoryFgDark,
                AppColors.tierStoryBorderDark,
              )
            : (
                AppColors.tierStoryBgLight,
                AppColors.tierStoryFgLight,
                AppColors.tierStoryBorderLight,
              ),
      IssueType.task =>
        isDark
            ? (
                AppColors.tierTaskBgDark,
                AppColors.tierTaskFgDark,
                AppColors.tierTaskBorderDark,
              )
            : (
                AppColors.tierTaskBgLight,
                AppColors.tierTaskFgLight,
                AppColors.tierTaskBorderLight,
              ),
      IssueType.subTask =>
        isDark
            ? (
                AppColors.tierSubtaskBgDark,
                AppColors.tierSubtaskFgDark,
                AppColors.tierSubtaskBorderDark,
              )
            : (
                AppColors.tierSubtaskBgLight,
                AppColors.tierSubtaskFgLight,
                AppColors.tierSubtaskBorderLight,
              ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
        border: Border.all(color: border, width: AppSizes.borderSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IssueTypeIcon(type: type, size: AppSizes.iconXXSmall),
          const SizedBox(width: 4),
          Text(
            type.label,
            style: context.typography.monoMicro.copyWith(
              color: fg,
              fontWeight: type == IssueType.epic
                  ? FontWeight.w700
                  : FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
