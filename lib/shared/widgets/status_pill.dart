import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class StatusPill extends StatelessWidget {
  final IssueStatus status;

  const StatusPill({super.key, required this.status});

  static Color accentColorFor(IssueStatus status) {
    switch (status) {
      case IssueStatus.backlog:
        return AppColors.statusBacklog;
      case IssueStatus.todo:
        return AppColors.statusTodo;
      case IssueStatus.inProgress:
        return AppColors.statusInProgress;
      case IssueStatus.review:
        return AppColors.statusReview;
      case IssueStatus.done:
        return AppColors.statusDone;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color bg, Color fg) = switch (status) {
      IssueStatus.backlog =>
        isDark
            ? (AppColors.statusBacklogBgDark, AppColors.statusBacklogFgDark)
            : (AppColors.statusBacklogBgLight, AppColors.statusBacklogFgLight),
      IssueStatus.todo =>
        isDark
            ? (AppColors.statusTodoBgDark, AppColors.statusTodoFgDark)
            : (AppColors.statusTodoBgLight, AppColors.statusTodoFgLight),
      IssueStatus.inProgress =>
        isDark
            ? (
                AppColors.statusInProgressBgDark,
                AppColors.statusInProgressFgDark,
              )
            : (
                AppColors.statusInProgressBgLight,
                AppColors.statusInProgressFgLight,
              ),
      IssueStatus.review =>
        isDark
            ? (AppColors.statusReviewBgDark, AppColors.statusReviewFgDark)
            : (AppColors.statusReviewBgLight, AppColors.statusReviewFgLight),
      IssueStatus.done =>
        isDark
            ? (AppColors.statusDoneBgDark, AppColors.statusDoneFgDark)
            : (AppColors.statusDoneBgLight, AppColors.statusDoneFgLight),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusMax),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == IssueStatus.inProgress) ...[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.statusInProgress,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            status == IssueStatus.done ? '✓ Done' : status.label,
            style: TextStyle(
              fontSize: AppSizes.fontXXSmall,
              fontWeight: status == IssueStatus.backlog
                  ? FontWeight.w500
                  : FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
