import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/work_item.dart';
import '../../../providers/workspace_provider.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../calendar/widgets/month_calendar_grid.dart';

class ProjectCalendarTab extends ConsumerWidget {
  final List<WorkItem> filteredItems;

  const ProjectCalendarTab({super.key, required this.filteredItems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final projects = ref.watch(workspaceProvider).projects;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: MonthCalendarGrid(
        items: filteredItems,
        projects: projects,
        showProjectColors: false,
        cellMinHeight: AppSizes.calendarCellMinHeight,
        headerAccessory: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
            border: Border.all(color: colors.uniformBorder),
          ),
          child: Text(
            'Scheduled Deadlines',
            style: TextStyle(
              fontSize: AppSizes.fontXXSmall,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
