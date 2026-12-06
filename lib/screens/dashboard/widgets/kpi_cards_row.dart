import 'package:flutter/material.dart';

import '../../../models/enums.dart';
import '../../../models/work_item.dart';
import '../../../shared/responsive.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';

class KpiCardsRow extends StatelessWidget {
  final int activeProjectsCount;
  final List<WorkItem> filteredItems;

  const KpiCardsRow({
    super.key,
    required this.activeProjectsCount,
    required this.filteredItems,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final openEpicsCount = filteredItems
        .where((i) => i.isEpic && i.status != IssueStatus.done)
        .length;
    final stories = filteredItems.where((i) => i.isStory).toList();
    final inProgressCount = stories
        .where((i) => i.status == IssueStatus.inProgress)
        .length;
    final totalPoints = stories.fold<int>(0, (sum, item) => sum + item.points);

    final cards = [
      _KpiCard(
        title: 'Active Projects',
        value: '$activeProjectsCount',
        icon: Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.statusInProgress.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          child: Text(
            '#',
            style: context.typography.monoSmall.copyWith(
              color: const Color(0xFF818CF8),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
            border: Border.all(color: colors.uniformBorder),
          ),
          child: Text(
            'PORTFOLIO',
            style: TextStyle(
              fontSize: AppSizes.fontMicro,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
      _KpiCard(
        title: 'Open Epics',
        value: '$openEpicsCount',
        icon: const IssueTypeIcon(type: IssueType.epic, size: 16),
        trailing: Text(
          'Initiative scope',
          style: TextStyle(
            fontSize: AppSizes.fontXXSmall,
            color: colors.textMuted,
          ),
        ),
      ),
      _KpiCard(
        title: 'Stories In Progress',
        value: '$inProgressCount',
        icon: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.statusInProgress,
            shape: BoxShape.circle,
          ),
        ),
        trailing: Text(
          'Active work',
          style: TextStyle(
            fontSize: AppSizes.fontXXSmall,
            color: colors.textMuted,
          ),
        ),
      ),
      _KpiCard(
        title: 'Total Story Points',
        value: '$totalPoints',
        icon: Text(
          'PTS',
          style: context.typography.monoSmall.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: Text(
          'Story effort',
          style: TextStyle(
            fontSize: AppSizes.fontXXSmall,
            color: colors.textMuted,
          ),
        ),
      ),
    ];

    final isDesktop = Responsive.isDesktop(context);
    if (isDesktop) {
      return Row(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            Expanded(child: cards[i]),
            if (i < cards.length - 1) const SizedBox(width: 14),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 14),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 14),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final Widget icon;
  final Widget trailing;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: AppSizes.fontXXSmall,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
              icon,
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: context.typography.monoLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              trailing,
            ],
          ),
        ],
      ),
    );
  }
}
