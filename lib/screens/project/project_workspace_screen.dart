import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_routes.dart';
import '../../providers/filter_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/responsive.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../shell/quick_create_modal.dart';
import 'tabs/backlog_tab.dart';
import 'tabs/board_tab.dart';
import 'tabs/list_tree_tab.dart';
import 'tabs/project_calendar_tab.dart';
import 'tabs/summary_tab.dart';
import 'widgets/project_filter_bar.dart';

class ProjectWorkspaceScreen extends ConsumerWidget {
  const ProjectWorkspaceScreen({super.key});

  String _formatTimestamp(Object? value) {
    if (value == null) return '—';
    final DateTime? parsed = value is DateTime
        ? value
        : DateTime.tryParse(value.toString().trim());
    if (parsed != null) {
      final local = parsed.toLocal();
      final y = local.year.toString().padLeft(4, '0');
      final m = local.month.toString().padLeft(2, '0');
      final d = local.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }
    final raw = value.toString().trim();
    return raw.isEmpty ? '—' : raw;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final nav = ref.watch(navigationProvider);
    final workspace = ref.watch(workspaceProvider);
    final proj = workspace.projectById(nav.activeProjectId);

    if (proj == null) {
      return Center(
        child: Text(
          'No projects available. Create one to begin.',
          style: TextStyle(color: colors.textMuted),
        ),
      );
    }

    final filteredItems = ref.watch(filteredProjectItemsProvider(proj.id));
    final isMobile = Responsive.isMobile(context);

    const tabs = [
      ProjectTab.summary,
      ProjectTab.backlog,
      ProjectTab.board,
      ProjectTab.list,
      ProjectTab.calendar,
    ];

    final effectiveTab = tabs.contains(nav.projectTab)
        ? nav.projectTab
        : ProjectTab.board;

    final Widget tabContent = switch (effectiveTab) {
      ProjectTab.summary => SummaryTab(project: proj),
      ProjectTab.backlog => BacklogTab(
        project: proj,
        filteredItems: filteredItems,
      ),
      ProjectTab.board => BoardTab(project: proj, filteredItems: filteredItems),
      ProjectTab.list => ListTreeTab(
        projectId: proj.id,
        filteredItems: filteredItems,
      ),
      ProjectTab.calendar => ProjectCalendarTab(filteredItems: filteredItems),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? AppSizes.spaceMedium : AppSizes.spaceLarge,
        AppSizes.spaceMedium,
        isMobile ? AppSizes.spaceMedium : AppSizes.spaceLarge,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              border: Border.all(color: colors.uniformBorder),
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: proj.color,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusMedium,
                            ),
                          ),
                          child: Text(
                            proj.name.isNotEmpty
                                ? proj.name[0].toUpperCase()
                                : 'P',
                            style: context.typography.monoMedium.copyWith(
                              color: proj.onColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    proj.name,
                                    style: TextStyle(
                                      fontSize: AppSizes.fontMedium,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.elevated,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusXSmall,
                                      ),
                                      border: Border.all(
                                        color: colors.uniformBorder,
                                      ),
                                    ),
                                    child: Text(
                                      proj.milestone,
                                      style: context.typography.monoMicro
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ),
                                  if (proj.isClosed)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .errorContainer,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radiusXSmall,
                                        ),
                                      ),
                                      child: Text(
                                        'CLOSED',
                                        style: context.typography.monoMicro
                                            .copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .error,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                proj.isClosed
                                    ? 'Created ${_formatTimestamp(proj.createdAt)} · Closed ${_formatTimestamp(proj.closedAt)}'
                                    : 'Created ${_formatTimestamp(proj.createdAt)} · ${proj.description}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXXSmall,
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            if (proj.isClosed) {
                              ref
                                  .read(workspaceProvider.notifier)
                                  .reopenProject(proj.id);
                              ref
                                  .read(navigationProvider.notifier)
                                  .showToast(
                                    'Reopened ${proj.name}',
                                    undoable: true,
                                  );
                            } else {
                              ref
                                  .read(workspaceProvider.notifier)
                                  .closeProject(proj.id);
                              ref
                                  .read(navigationProvider.notifier)
                                  .showToast(
                                    'Closed ${proj.name}',
                                    undoable: true,
                                  );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            proj.isClosed ? 'Reopen Project' : 'Close Project',
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => QuickCreateModal.show(
                            context,
                            presetProjectId: proj.id,
                          ),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Text('+ Create Issue'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final tab in tabs) ...[
                        _WorkspaceTabChip(
                          label: tab.label,
                          active: effectiveTab == tab,
                          onTap: () => ref
                              .read(navigationProvider.notifier)
                              .selectProjectTab(tab),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (effectiveTab != ProjectTab.summary) ...[
            const SizedBox(height: 12),
            ProjectFilterBar(projectId: proj.id),
          ],
          const SizedBox(height: 12),
          Expanded(child: tabContent),
        ],
      ),
    );
  }
}

class _WorkspaceTabChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _WorkspaceTabChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : colors.elevated,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(
            color: active ? AppColors.primary : colors.uniformBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontXSmall,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.onPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
