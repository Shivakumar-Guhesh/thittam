import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/enums.dart';
import '../../../models/project.dart';
import '../../../models/sprint.dart';
import '../../../models/work_item.dart';
import '../../../providers/filter_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/responsive.dart';
import '../../../shared/utils/calendar_utils.dart';
import '../../../shared/utils/hierarchy_utils.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';
import '../../shell/quick_create_modal.dart';

class BacklogTab extends ConsumerWidget {
  final Project project;
  final List<WorkItem> filteredItems;

  const BacklogTab({
    super.key,
    required this.project,
    required this.filteredItems,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final workspace = ref.watch(workspaceProvider);
    final filter = ref.watch(filterProvider);

    final allProjItems = workspace.itemsForProject(project.id);
    final epics = workspace.epicsForProject(project.id);
    final allStories = workspace.storiesForProject(project.id);
    final filteredStories = filteredItems.where((i) => i.isStory).toList();

    final allProjectSprints = workspace.sprintsForProject(
      project.id,
      includeClosed: true,
    );
    final openSprints = allProjectSprints
        .where((s) => s.state != SprintState.closed)
        .toList();
    final closedSprints = allProjectSprints
        .where((s) => s.state == SprintState.closed)
        .toList();
    final backlogItems = filteredStories
        .where((i) => i.sprintId == null)
        .toList();
    final backlogPts = backlogItems.fold<int>(0, (sum, i) => sum + i.points);

    final epicsSidebar = filter.epicsPanelOpen
        ? UniformCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.uniformBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'EPICS',
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: colors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => QuickCreateModal.show(
                          context,
                          presetProjectId: project.id,
                          presetType: IssueType.epic,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusXSmall,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            '+ Epic',
                            style: context.typography.monoMicro.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => ref
                            .read(filterProvider.notifier)
                            .setEpicsPanelOpen(false),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            '✕',
                            style: TextStyle(
                              fontSize: AppSizes.fontXSmall,
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => ref
                      .read(filterProvider.notifier)
                      .clearBacklogEpicFilter(),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: filter.backlogEpicFilter == null
                          ? colors.elevated
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusMedium,
                      ),
                      border: Border.all(
                        color: filter.backlogEpicFilter == null
                            ? colors.uniformBorder
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'All Stories',
                          style: TextStyle(
                            fontSize: AppSizes.fontXSmall,
                            fontWeight: filter.backlogEpicFilter == null
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: filter.backlogEpicFilter == null
                                ? colors.textPrimary
                                : colors.textSecondary,
                          ),
                        ),
                        Text(
                          '${allStories.length}',
                          style: context.typography.monoSmall.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...epics.map((ep) {
                  final childStories = allStories
                      .where((i) => i.parentId == ep.id)
                      .toList();
                  final pct = HierarchyUtils.computeSubtreeProgress(
                    ep.id,
                    allProjItems,
                  );
                  final epicPts = HierarchyUtils.computeEpicPoints(
                    ep.id,
                    allProjItems,
                  );
                  final active = filter.backlogEpicFilter == ep.id;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      onTap: () => ref
                          .read(filterProvider.notifier)
                          .toggleBacklogEpicFilter(ep.id),
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusMedium,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: active ? colors.elevated : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusMedium,
                          ),
                          border: Border.all(
                            color: active
                                ? colors.uniformBorder
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const IssueTypeIcon(
                                  type: IssueType.epic,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  ep.id,
                                  style: context.typography.monoMicro.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                                const Spacer(),
                                Tooltip(
                                  message: 'Open Epic Details',
                                  child: InkWell(
                                    onTap: () => ref
                                        .read(navigationProvider.notifier)
                                        .openIssueDrawer(ep.id),
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusXSmall,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Icon(
                                        Icons.open_in_new_rounded,
                                        size: 13,
                                        color: colors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ep.title,
                              style: TextStyle(
                                fontSize: AppSizes.fontXSmall,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${childStories.length} stories · ${epicPts.done}/${epicPts.total} pts',
                              style: context.typography.monoMicro.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: AppSizes.progressBarHeight,
                                    decoration: BoxDecoration(
                                      color: colors.elevated,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusMax,
                                      ),
                                      border: Border.all(
                                        color: colors.uniformBorder,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: (pct / 100).clamp(0.0, 1.0),
                                      child: Container(
                                        color: isDark
                                            ? AppColors.primary
                                            : AppColors.statusTodo,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '$pct%',
                                  style: context.typography.monoMicro.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          )
        : OutlinedButton(
            onPressed: () =>
                ref.read(filterProvider.notifier).setEpicsPanelOpen(true),
            child: const Text('▸ Epics'),
          );

    final sprintsAndBacklog = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final sprint in openSprints) ...[
          _SprintContainer(
            project: project,
            sprint: sprint,
            items: filteredStories
                .where((i) => i.sprintId == sprint.id)
                .toList(),
            projectSprints: openSprints,
            presetEpicId: filter.backlogEpicFilter,
          ),
          const SizedBox(height: 16),
        ],
        UniformCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.elevated.withValues(alpha: 0.6),
                  border: Border(
                    bottom: BorderSide(color: colors.uniformBorder),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Story Backlog',
                          style: TextStyle(
                            fontSize: AppSizes.fontXSmall,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '($backlogPts pts · ${backlogItems.length} stories)',
                          style: context.typography.monoSmall.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () {
                        final created = ref
                            .read(workspaceProvider.notifier)
                            .createSprint(project.id);
                        ref
                            .read(navigationProvider.notifier)
                            .showToast(
                              'Created ${created.name}',
                              undoable: true,
                            );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('+ Create Sprint'),
                    ),
                  ],
                ),
              ),
              if (backlogItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Story backlog is clear for this filter.',
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                )
              else
                for (var idx = 0; idx < backlogItems.length; idx++)
                  _BacklogIssueRow(
                    item: backlogItems[idx],
                    projectSprints: openSprints,
                    showBottomBorder: idx < backlogItems.length - 1,
                  ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.elevated.withValues(alpha: 0.3),
                  border: Border(top: BorderSide(color: colors.uniformBorder)),
                ),
                child: InkWell(
                  onTap: () => QuickCreateModal.show(
                    context,
                    presetProjectId: project.id,
                    presetType: IssueType.story,
                    presetParentId: filter.backlogEpicFilter,
                    presetSprintId: 'BACKLOG',
                  ),
                  child: Text(
                    '+ Create story in Backlog',
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (closedSprints.isNotEmpty) ...[
          const SizedBox(height: 16),
          UniformCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMPLETED SPRINTS (${closedSprints.length})',
                  style: TextStyle(
                    fontSize: AppSizes.fontMicro,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                for (var idx = 0; idx < closedSprints.length; idx++) ...[
                  Builder(
                    builder: (context) {
                      final sp = closedSprints[idx];
                      final spDoneCount = allStories
                          .where(
                            (i) =>
                                i.sprintId == sp.id &&
                                i.status == IssueStatus.done,
                          )
                          .length;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: idx < closedSprints.length - 1
                              ? Border(
                                  bottom: BorderSide(
                                    color: colors.uniformBorder,
                                  ),
                                )
                              : null,
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  sp.name,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontXSmall,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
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
                                    border: Border.all(
                                      color: colors.uniformBorder,
                                    ),
                                  ),
                                  child: Text(
                                    'CLOSED',
                                    style: context.typography.monoMicro,
                                  ),
                                ),
                                Text(
                                  '$spDoneCount done · Closed ${CalendarUtils.formatDisplayDateTime(sp.completedAt)}',
                                  style: context.typography.monoSmall.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            OutlinedButton(
                              onPressed: () {
                                ref
                                    .read(workspaceProvider.notifier)
                                    .reopenSprint(sp.id);
                                ref
                                    .read(navigationProvider.notifier)
                                    .showToast(
                                      'Reopened ${sp.name}',
                                      undoable: true,
                                    );
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 28),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              child: const Text('Reopen Sprint'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );

    final isDesktop = Responsive.isDesktop(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (filter.epicsPanelOpen)
                  SizedBox(width: AppSizes.epicsPanelWidth, child: epicsSidebar)
                else
                  epicsSidebar,
                const SizedBox(width: 16),
                Expanded(child: sprintsAndBacklog),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                epicsSidebar,
                const SizedBox(height: 16),
                sprintsAndBacklog,
              ],
            ),
    );
  }
}

class _SprintContainer extends ConsumerWidget {
  final Project project;
  final Sprint sprint;
  final List<WorkItem> items;
  final List<Sprint> projectSprints;
  final String? presetEpicId;

  const _SprintContainer({
    required this.project,
    required this.sprint,
    required this.items,
    required this.projectSprints,
    this.presetEpicId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final totalPts = items.fold<int>(0, (sum, i) => sum + i.points);
    final donePts = items
        .where((i) => i.status == IssueStatus.done)
        .fold<int>(0, (sum, i) => sum + i.points);

    return UniformCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: colors.elevated.withValues(alpha: 0.6),
              border: Border(bottom: BorderSide(color: colors.uniformBorder)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      sprint.name,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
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
                        color: sprint.state == SprintState.active
                            ? AppColors.primary
                            : colors.surface,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusXSmall,
                        ),
                        border: sprint.state == SprintState.active
                            ? null
                            : Border.all(color: colors.uniformBorder),
                      ),
                      child: Text(
                        sprint.state.jsonValue.toUpperCase(),
                        style: context.typography.monoMicro.copyWith(
                          color: sprint.state == SprintState.active
                              ? AppColors.onPrimary
                              : colors.textSecondary,
                          fontWeight: sprint.state == SprintState.active
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (!Responsive.isMobile(context))
                      Text(
                        sprint.startedAt != null
                            ? '${sprint.startDate} → ${sprint.endDate} · Started ${CalendarUtils.formatDisplayDateTime(sprint.startedAt)}'
                            : '${sprint.startDate} → ${sprint.endDate}',
                        style: TextStyle(
                          fontSize: AppSizes.fontXXSmall,
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Text(
                      '$donePts/$totalPts pts (${items.length} stories)',
                      style: context.typography.monoSmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (sprint.state == SprintState.future)
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(workspaceProvider.notifier)
                              .startSprint(sprint.id);
                          ref
                              .read(navigationProvider.notifier)
                              .showToast(
                                'Started ${sprint.name}',
                                undoable: true,
                              );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 28),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: const Text('Start Sprint'),
                      )
                    else
                      OutlinedButton(
                        onPressed: () {
                          ref
                              .read(workspaceProvider.notifier)
                              .completeSprint(sprint.id);
                          ref
                              .read(navigationProvider.notifier)
                              .showToast(
                                'Completed ${sprint.name} — unfinished stories moved to Backlog',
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
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'No stories assigned to ${sprint.name} matching current filters.',
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    color: colors.textMuted,
                  ),
                ),
              ),
            )
          else
            for (var idx = 0; idx < items.length; idx++)
              _BacklogIssueRow(
                item: items[idx],
                projectSprints: projectSprints,
                showBottomBorder: idx < items.length - 1,
              ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colors.elevated.withValues(alpha: 0.3),
              border: Border(top: BorderSide(color: colors.uniformBorder)),
            ),
            child: InkWell(
              onTap: () => QuickCreateModal.show(
                context,
                presetProjectId: project.id,
                presetType: IssueType.story,
                presetParentId: presetEpicId,
                presetSprintId: sprint.id,
              ),
              child: Text(
                '+ Create story in ${sprint.name}',
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BacklogIssueRow extends ConsumerStatefulWidget {
  final WorkItem item;
  final List<Sprint> projectSprints;
  final bool showBottomBorder;

  const _BacklogIssueRow({
    required this.item,
    required this.projectSprints,
    required this.showBottomBorder,
  });

  @override
  ConsumerState<_BacklogIssueRow> createState() => _BacklogIssueRowState();
}

class _BacklogIssueRowState extends ConsumerState<_BacklogIssueRow> {
  bool _editingTitle = false;
  late TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title);
  }

  @override
  void didUpdateWidget(covariant _BacklogIssueRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.title != widget.item.title && !_editingTitle) {
      _titleController.text = widget.item.title;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _commitTitle() {
    final trimmed = _titleController.text.trim();
    setState(() => _editingTitle = false);
    if (trimmed.isNotEmpty && trimmed != widget.item.title) {
      final changed = ref
          .read(workspaceProvider.notifier)
          .updateWorkItem(widget.item.copyWith(title: trimmed));
      if (changed) {
        ref
            .read(navigationProvider.notifier)
            .showToast('Updated ${widget.item.id}', undoable: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final errorScheme = Theme.of(context).colorScheme;
    final workspace = ref.watch(workspaceProvider);
    final parent = widget.item.parentId != null
        ? workspace.itemById(widget.item.parentId!)
        : null;
    final isBlocked = workspace.isItemBlocked(widget.item);
    final hasAc = widget.item.acceptanceCriteria.isNotEmpty;

    return InkWell(
      onTap: () =>
          ref.read(navigationProvider.notifier).openIssueDrawer(widget.item.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: widget.showBottomBorder
              ? Border(bottom: BorderSide(color: colors.uniformBorder))
              : null,
        ),
        child: Row(
          children: [
            IssueTypeIcon(type: widget.item.type, size: 16),
            const SizedBox(width: 10),
            Text(
              widget.item.id,
              style: context.typography.monoMedium.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _editingTitle
                  ? TextField(
                      controller: _titleController,
                      autofocus: true,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                      onSubmitted: (_) => _commitTitle(),
                      onTapOutside: (_) => _commitTitle(),
                    )
                  : GestureDetector(
                      onDoubleTap: () => setState(() {
                        _titleController.text = widget.item.title;
                        _editingTitle = true;
                      }),
                      child: Tooltip(
                        message: 'Double-click to inline edit summary',
                        child: Text(
                          widget.item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppSizes.fontXSmall,
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
            ),
            if (isBlocked) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: errorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                ),
                child: Text(
                  'BLOCKED',
                  style: context.typography.monoMicro.copyWith(
                    color: errorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            if (hasAc && Responsive.isDesktop(context)) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                  border: Border.all(color: colors.uniformBorder),
                ),
                child: Text(
                  'AC ${widget.item.completedCriteriaCount}/${widget.item.acceptanceCriteria.length}',
                  style: context.typography.monoMicro.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
            if (parent != null && Responsive.isDesktop(context)) ...[
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(maxWidth: 140),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                  border: Border.all(color: colors.uniformBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IssueTypeIcon(type: IssueType.epic, size: 10),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        parent.id,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.monoMicro.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(width: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppDropdown<String?>(
                  compact: true,
                  value:
                      widget.projectSprints.any(
                        (s) => s.id == widget.item.sprintId,
                      )
                      ? widget.item.sprintId
                      : null,
                  textStyle: TextStyle(
                    fontSize: AppSizes.fontXXSmall,
                    color: colors.textSecondary,
                  ),
                  options: [
                    const AppDropdownOption<String?>(
                      value: null,
                      label: 'Backlog',
                    ),
                    ...widget.projectSprints.map(
                      (s) => AppDropdownOption<String?>(
                        value: s.id,
                        label: s.name,
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    ref
                        .read(workspaceProvider.notifier)
                        .updateWorkItem(
                          widget.item.copyWith(
                            sprintId: val,
                            clearSprintId: val == null,
                          ),
                        );
                    ref
                        .read(navigationProvider.notifier)
                        .showToast(
                          'Updated sprint for ${widget.item.id}',
                          undoable: true,
                        );
                  },
                ),
                AppDropdown<IssueStatus>(
                  compact: true,
                  value: widget.item.status,
                  options: IssueStatus.values
                      .map((s) => AppDropdownOption(value: s, label: s.label))
                      .toList(),
                  onChanged: (val) {
                    ref
                        .read(workspaceProvider.notifier)
                        .updateWorkItem(widget.item.copyWith(status: val));
                    ref
                        .read(navigationProvider.notifier)
                        .showToast('Updated ${widget.item.id}', undoable: true);
                  },
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMax),
                    border: Border.all(color: colors.uniformBorder),
                  ),
                  child: Text(
                    '${widget.item.points}',
                    style: context.typography.monoSmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                PriorityBadge(priority: widget.item.priority),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
