import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class PriorityBadge extends StatelessWidget {
  final IssuePriority priority;

  const PriorityBadge({super.key, required this.priority});

  Color _arrowColor() {
    switch (priority) {
      case IssuePriority.highest:
        return AppColors.priorityHighest;
      case IssuePriority.high:
        return AppColors.priorityHigh;
      case IssuePriority.medium:
        return AppColors.priorityMedium;
      case IssuePriority.low:
        return AppColors.priorityLow;
      case IssuePriority.lowest:
        return AppColors.priorityLowest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;

    return Tooltip(
      message: 'Priority: ${priority.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: colors.elevated,
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          border: Border.all(
            color: colors.uniformBorder,
            width: AppSizes.borderSmall,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              priority.arrowSymbol,
              style: context.typography.monoSmall.copyWith(
                color: _arrowColor(),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              priority.label,
              style: TextStyle(
                fontSize: AppSizes.fontXXSmall,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
