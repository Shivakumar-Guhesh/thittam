import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants/app_routes.dart';
import '../../../models/enums.dart';
import '../../../models/project.dart';
import '../../../models/sprint.dart';
import '../../../models/work_item.dart';
import '../../../providers/filter_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';

class BoardTab extends ConsumerWidget {
  final Project project;
  final List<WorkItem> filteredItems;

  const BoardTab({
    super.key,
    required this.project,
    required this.filteredItems,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final workspace = ref.watch(workspaceProvider);
    final filter = ref.watch(filterProvider);
    final compact = ref.watch(settingsProvider.select((s) => s.compactDensity));

    Sprint? activeSprint;
    for (final s in workspace.sprints) {
      if (s.projectId == project.id && s.state == SprintState.active) {
        activeSprint = s;
        break;
      }
    }

    // All execution on the Kanban board happens strictly at the Story level.
    final storyItems = filteredItems.where((i) => i.isStory).toList();
    final boardItems = activeSprint != null
        ? storyItems.where((i) => i.sprintId == activeSprint!.id).toList()
        : storyItems;

    final sprintBanner = activeSprint != null
        ? Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              border: Border.all(color: colors.uniformBorder),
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
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusXSmall,
                        ),
                      ),
                      child: Text(
                        'ACTIVE SPRINT',
                        style: context.typography.monoMicro.copyWith(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      activeSprint.name,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      activeSprint.goal,
                      style: TextStyle(
                        fontSize: AppSizes.fontXXSmall,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Text(
                      '${activeSprint.startDate} → ${activeSprint.endDate}',
                      style: context.typography.monoSmall.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        ref
                            .read(workspaceProvider.notifier)
                            .completeSprint(activeSprint!.id);
                        ref
                            .read(navigationProvider.notifier)
                            .showToast(
                              'Completed ${activeSprint.name} — unfinished stories moved to Backlog',
                              undoable: true,
                            );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 28),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Complete Sprint'),
                    ),
                  ],
                ),
              ],
            ),
          )
        : Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              border: Border.all(color: colors.uniformBorder),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  'Showing all project stories (no active sprint running)',
                  style: TextStyle(
                    fontSize: AppSizes.fontXXSmall,
                    color: colors.textSecondary,
                  ),
                ),
                OutlinedButton(
                  onPressed: () => ref
                      .read(navigationProvider.notifier)
                      .selectProjectTab(ProjectTab.backlog),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('Manage Sprints in Backlog'),
                ),
              ],
            ),
          );

    if (filter.boardGroupBy == BoardGroupBy.epic) {
      final epics = workspace.epicsForProject(project.id);
      final epicIds = epics.map((e) => e.id).toSet();

      final groups = [
        for (final ep in epics)
          (
            epic: ep as WorkItem?,
            title: '${ep.id} — ${ep.title}',
            items: boardItems.where((i) => i.parentId == ep.id).toList(),
          ),
        (
          epic: null,
          title: 'Standalone Stories (No Epic)',
          items: boardItems
              .where((i) => i.parentId == null || !epicIds.contains(i.parentId))
              .toList(),
        ),
      ].where((g) => g.items.isNotEmpty).toList();

      return ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          sprintBanner,
          if (groups.isEmpty)
            UniformCard(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Text(
                  'No stories match the current board filters.',
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    color: colors.textMuted,
                  ),
                ),
              ),
            )
          else
            for (final group in groups) ...[
              UniformCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      onTap: group.epic != null
                          ? () => ref
                                .read(navigationProvider.notifier)
                                .openIssueDrawer(group.epic!.id)
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.elevated.withValues(alpha: 0.7),
                          border: Border(
                            bottom: BorderSide(color: colors.uniformBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            IssueTypeIcon(
                              type: group.epic != null
                                  ? IssueType.epic
                                  : IssueType.story,
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                group.title,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${group.items.length} stories · ${group.items.fold<int>(0, (s, i) => s + i.points)} pts',
                              style: context.typography.monoSmall.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < IssueStatus.values.length; i++)
                              _SwimlaneColumnCell(
                                status: IssueStatus.values[i],
                                items: group.items
                                    .where(
                                      (x) => x.status == IssueStatus.values[i],
                                    )
                                    .toList(),
                                compact: compact,
                                showRightBorder:
                                    i < IssueStatus.values.length - 1,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sprintBanner,
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final status in IssueStatus.values) ...[
                  _KanbanColumn(
                    status: status,
                    items: boardItems.where((i) => i.status == status).toList(),
                    compact: compact,
                  ),
                  const SizedBox(width: 14),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KanbanColumn extends ConsumerWidget {
  final IssueStatus status;
  final List<WorkItem> items;
  final bool compact;

  const _KanbanColumn({
    required this.status,
    required this.items,
    required this.compact,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final colAccent = StatusPill.accentColorFor(status);
    final totalPts = items.fold<int>(0, (sum, i) => sum + i.points);

    return DragTarget<WorkItem>(
      onAcceptWithDetails: (details) {
        final dropped = details.data;
        if (dropped.status != status) {
          final changed = ref
              .read(workspaceProvider.notifier)
              .updateWorkItem(dropped.copyWith(status: status));
          if (changed) {
            ref
                .read(navigationProvider.notifier)
                .showToast(
                  'Moved ${dropped.id} to ${status.label}',
                  undoable: true,
                );
          }
        }
      },
      builder: (context, candidateData, _) {
        final isHovering = candidateData.isNotEmpty;
        return Container(
          width: 280,
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            border: Border.all(
              color: isHovering
                  ? colors.uniformBorderHover
                  : colors.uniformBorder,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(height: 4, color: colAccent),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: colAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                status.label,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.elevated,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMax,
                              ),
                              border: Border.all(color: colors.uniformBorder),
                            ),
                            child: Text(
                              '${items.length} · ${totalPts}p',
                              style: context.typography.monoSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.kanbanColumnMinHeight,
                        maxHeight: 540,
                      ),
                      child: items.isEmpty
                          ? Container(
                              height: 96,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMedium,
                                ),
                                border: Border.all(color: colors.uniformBorder),
                              ),
                              child: Text(
                                'Drop stories here',
                                style: TextStyle(
                                  fontSize: AppSizes.fontXXSmall,
                                  color: colors.textMuted,
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, idx) => _KanbanCard(
                                item: items[idx],
                                compact: compact,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SwimlaneColumnCell extends ConsumerWidget {
  final IssueStatus status;
  final List<WorkItem> items;
  final bool compact;
  final bool showRightBorder;

  const _SwimlaneColumnCell({
    required this.status,
    required this.items,
    required this.compact,
    required this.showRightBorder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    return DragTarget<WorkItem>(
      onAcceptWithDetails: (details) {
        final dropped = details.data;
        if (dropped.status != status) {
          final changed = ref
              .read(workspaceProvider.notifier)
              .updateWorkItem(dropped.copyWith(status: status));
          if (changed) {
            ref
                .read(navigationProvider.notifier)
                .showToast(
                  'Moved ${dropped.id} to ${status.label}',
                  undoable: true,
                );
          }
        }
      },
      builder: (context, candidateData, _) {
        return Container(
          width: 240,
          constraints: const BoxConstraints(
            minHeight: AppSizes.swimlaneCellMinHeight,
          ),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty
                ? colors.elevated.withValues(alpha: 0.4)
                : null,
            border: showRightBorder
                ? Border(right: BorderSide(color: colors.uniformBorder))
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    status.label.toUpperCase(),
                    style: context.typography.monoMicro.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  Text(
                    '${items.length}',
                    style: context.typography.monoMicro.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final item in items) ...[
                _KanbanCard(item: item, compact: compact),
                const SizedBox(height: 8),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _KanbanCard extends ConsumerWidget {
  final WorkItem item;
  final bool compact;

  const _KanbanCard({required this.item, required this.compact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final errorScheme = Theme.of(context).colorScheme;
    final workspace = ref.watch(workspaceProvider);
    final parent = item.parentId != null
        ? workspace.itemById(item.parentId!)
        : null;
    final isBlocked = workspace.isItemBlocked(item);
    final tierColor = IssueTypeIcon.accentColorFor(item.type);
    final statusIdx = IssueStatus.values.indexOf(item.status);

    final cardWidget = UniformCard(
      onTap: () =>
          ref.read(navigationProvider.notifier).openIssueDrawer(item.id),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 4,
            child: ColoredBox(color: tierColor),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              compact ? AppSizes.compactCardPadding : 12,
              compact ? AppSizes.compactCardPadding : 12,
              compact ? AppSizes.compactCardPadding : 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IssueTypeIcon(type: item.type, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      item.id,
                      style: context.typography.monoSmall.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    if (isBlocked) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: errorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusXSmall,
                          ),
                        ),
                        child: Text(
                          'BLOCKED',
                          style: context.typography.monoMicro.copyWith(
                            color: errorScheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusXSmall,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Text(
                        '${item.points}p',
                        style: context.typography.monoMicro.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                    height: 1.35,
                  ),
                ),
                if (item.acceptanceCriteria.isNotEmpty ||
                    item.dueDate != null ||
                    item.dependsOn.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (item.acceptanceCriteria.isNotEmpty)
                        _CardMetaChip(
                          text:
                              'AC ${item.completedCriteriaCount}/${item.acceptanceCriteria.length}',
                        ),
                      if (item.dueDate != null)
                        _CardMetaChip(text: 'Due ${item.dueDate}'),
                      if (item.dependsOn.isNotEmpty && !isBlocked)
                        _CardMetaChip(text: '${item.dependsOn.length} deps'),
                    ],
                  ),
                ],
                if (parent != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusXSmall,
                      ),
                      border: Border.all(color: colors.uniformBorder),
                    ),
                    child: Row(
                      children: [
                        IssueTypeIcon(type: parent.type, size: 10),
                        const SizedBox(width: 4),
                        Text(parent.id, style: context.typography.monoMicro),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            parent.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppSizes.fontMicro,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PriorityBadge(priority: item.priority),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (statusIdx > 0)
                          _CardStepButton(
                            label: '←',
                            tooltip: 'Move Left',
                            onTap: () {
                              ref
                                  .read(workspaceProvider.notifier)
                                  .moveItemStatus(item.id, -1);
                              ref
                                  .read(navigationProvider.notifier)
                                  .showToast(
                                    'Moved ${item.id} to ${IssueStatus.values[statusIdx - 1].label}',
                                    undoable: true,
                                  );
                            },
                          ),
                        if (statusIdx > 0 &&
                            statusIdx < IssueStatus.values.length - 1)
                          const SizedBox(width: 4),
                        if (statusIdx < IssueStatus.values.length - 1)
                          _CardStepButton(
                            label: '→',
                            tooltip: 'Move Right',
                            onTap: () {
                              ref
                                  .read(workspaceProvider.notifier)
                                  .moveItemStatus(item.id, 1);
                              ref
                                  .read(navigationProvider.notifier)
                                  .showToast(
                                    'Moved ${item.id} to ${IssueStatus.values[statusIdx + 1].label}',
                                    undoable: true,
                                  );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Draggable<WorkItem>(
      data: item,
      feedback: SizedBox(
        width: 260,
        child: Material(
          color: Colors.transparent,
          child: Opacity(opacity: 0.9, child: cardWidget),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: cardWidget),
      child: cardWidget,
    );
  }
}

class _CardMetaChip extends StatelessWidget {
  final String text;

  const _CardMetaChip({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.elevated,
        borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
        border: Border.all(color: colors.uniformBorder),
      ),
      child: Text(
        text,
        style: context.typography.monoMicro.copyWith(
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _CardStepButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  const _CardStepButton({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
            border: Border.all(color: colors.uniformBorder),
          ),
          child: Text(
            label,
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
