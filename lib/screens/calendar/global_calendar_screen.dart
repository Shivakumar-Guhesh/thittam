import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/filter_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/responsive.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import 'widgets/month_calendar_grid.dart';

class GlobalCalendarScreen extends ConsumerWidget {
  const GlobalCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final workspace = ref.watch(workspaceProvider);
    final filter = ref.watch(filterProvider);
    final filteredItems = ref.watch(filteredGlobalCalendarItemsProvider);
    final isMobile = Responsive.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.maxDashboardWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Global Release Calendar',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cross-project schedule of due dates and milestones across your workspace.',
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 240,
                    child: AppDropdown<String?>(
                      expanded: true,
                      value: filter.globalCalendarProjectFilter,
                      options: [
                        const AppDropdownOption<String?>(
                          value: null,
                          label: 'All Projects',
                        ),
                        ...workspace.projects.map(
                          (p) => AppDropdownOption<String?>(
                            value: p.id,
                            label: p.name,
                            leading: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: p.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => ref
                          .read(filterProvider.notifier)
                          .setGlobalCalendarProject(v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (workspace.projects.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final proj in workspace.projects)
                      InkWell(
                        onTap: () => ref
                            .read(filterProvider.notifier)
                            .toggleGlobalCalendarProject(proj.id),
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusSmall,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: filter.globalCalendarProjectFilter == proj.id
                                ? colors.elevated
                                : colors.surface,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusSmall,
                            ),
                            border: Border.all(
                              color:
                                  filter.globalCalendarProjectFilter == proj.id
                                  ? colors.uniformBorderHover
                                  : colors.uniformBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: proj.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                proj.name,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXXSmall,
                                  fontWeight:
                                      filter.globalCalendarProjectFilter ==
                                          proj.id
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              MonthCalendarGrid(
                items: filteredItems,
                projects: workspace.projects,
                showProjectColors: true,
                cellMinHeight: AppSizes.globalCalendarCellMinHeight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
