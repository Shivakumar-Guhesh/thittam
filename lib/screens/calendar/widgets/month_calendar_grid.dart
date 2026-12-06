import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants/workspace_constants.dart';
import '../../../models/project.dart';
import '../../../models/work_item.dart';
import '../../../providers/filter_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../shared/utils/calendar_utils.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';

class MonthCalendarGrid extends ConsumerWidget {
  final List<WorkItem> items;
  final List<Project> projects;
  final bool showProjectColors;
  final double cellMinHeight;
  final Widget? headerAccessory;

  const MonthCalendarGrid({
    super.key,
    required this.items,
    required this.projects,
    this.showProjectColors = false,
    this.cellMinHeight = AppSizes.calendarCellMinHeight,
    this.headerAccessory,
  });

  Project? _findProject(String projectId) {
    for (final p in projects) {
      if (p.id == projectId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final filter = ref.watch(filterProvider);
    final year = filter.calendarYear;
    final month = filter.calendarMonth;
    final monthName = WorkspaceConstants.monthNames[month - 1];
    final cells = CalendarUtils.buildMonthCells(year, month);

    final now = DateTime.now();
    final todayIso = CalendarUtils.formatIsoDate(now.year, now.month, now.day);

    // Pad trailing cells so every row is a complete 7-column week
    final remainder = cells.length % 7;
    final paddedCells = remainder == 0
        ? cells
        : [...cells, ...List<int?>.filled(7 - remainder, null)];
    final weekCount = paddedCells.length ~/ 7;

    return UniformCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Calendar Toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.uniformBorder)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      '$monthName $year',
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    ?headerAccessory,
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CalendarNavButton(
                      label: '← Prev',
                      onTap: () => ref
                          .read(filterProvider.notifier)
                          .changeCalendarMonth(-1),
                    ),
                    const SizedBox(width: 6),
                    _CalendarNavButton(
                      label: 'Today',
                      muted: true,
                      onTap: () => ref
                          .read(filterProvider.notifier)
                          .resetCalendarToday(),
                    ),
                    const SizedBox(width: 6),
                    _CalendarNavButton(
                      label: 'Next →',
                      onTap: () => ref
                          .read(filterProvider.notifier)
                          .changeCalendarMonth(1),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Weekday Header Row
          Container(
            decoration: BoxDecoration(
              color: colors.elevated,
              border: Border(bottom: BorderSide(color: colors.uniformBorder)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: WorkspaceConstants.weekdayShortNames
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day.toUpperCase(),
                          style: TextStyle(
                            fontSize: AppSizes.fontXXSmall,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // 7-Column Weeks Grid
          for (var w = 0; w < weekCount; w++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var d = 0; d < 7; d++)
                    Expanded(
                      child: _buildDayCell(
                        context,
                        ref,
                        day: paddedCells[w * 7 + d],
                        year: year,
                        month: month,
                        todayIso: todayIso,
                        showRightBorder: d < 6,
                        showBottomBorder: w < weekCount - 1,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context,
    WidgetRef ref, {
    required int? day,
    required int year,
    required int month,
    required String todayIso,
    required bool showRightBorder,
    required bool showBottomBorder,
  }) {
    final colors = context.thittamColors;

    final border = Border(
      right: showRightBorder
          ? BorderSide(color: colors.uniformBorder)
          : BorderSide.none,
      bottom: showBottomBorder
          ? BorderSide(color: colors.uniformBorder)
          : BorderSide.none,
    );

    if (day == null) {
      return Container(
        constraints: BoxConstraints(minHeight: cellMinHeight),
        decoration: BoxDecoration(
          color: colors.canvas.withValues(alpha: 0.5),
          border: border,
        ),
      );
    }

    final dateStr = CalendarUtils.formatIsoDate(year, month, day);
    final dayItems = items.where((i) => i.dueDate == dateStr).toList();
    final isToday = dateStr == todayIso;

    return Container(
      constraints: BoxConstraints(minHeight: cellMinHeight),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: colors.surface, border: border),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: isToday
                    ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
                    : EdgeInsets.zero,
                decoration: isToday
                    ? BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusXSmall,
                        ),
                      )
                    : null,
                child: Text(
                  '$day',
                  style: context.typography.monoMedium.copyWith(
                    color: isToday ? AppColors.onPrimary : colors.textSecondary,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (dayItems.isNotEmpty)
                Text(
                  '${dayItems.length}',
                  style: context.typography.monoMicro.copyWith(
                    color: colors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ...dayItems.take(4).map((item) {
            final proj = _findProject(item.projectId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                onTap: () => ref
                    .read(navigationProvider.notifier)
                    .openIssueDrawer(item.id),
                borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                    border: Border.all(color: colors.uniformBorder),
                  ),
                  child: showProjectColors
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: proj?.color ?? colors.textMuted,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    item.id,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.typography.monoMicro
                                        .copyWith(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                IssueTypeIcon(type: item.type, size: 11),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppSizes.fontMicro,
                                fontWeight: FontWeight.w500,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            IssueTypeIcon(type: item.type, size: 11),
                            const SizedBox(width: 4),
                            Text(
                              item.id,
                              style: context.typography.monoMicro.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppSizes.fontMicro,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            );
          }),
          if (dayItems.length > 4)
            Text(
              '+${dayItems.length - 4} more',
              style: TextStyle(
                fontSize: AppSizes.fontMicro,
                color: colors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarNavButton extends StatelessWidget {
  final String label;
  final bool muted;
  final VoidCallback onTap;

  const _CalendarNavButton({
    required this.label,
    this.muted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: colors.elevated,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(color: colors.uniformBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontXSmall,
            color: muted ? colors.textSecondary : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
