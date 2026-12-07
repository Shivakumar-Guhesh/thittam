import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/enums.dart';
import '../../../models/work_item.dart';
import '../../../providers/filter_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/responsive.dart';
import '../../../shared/utils/hierarchy_utils.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';
import '../../shell/quick_create_modal.dart';

class ListTreeTab extends ConsumerStatefulWidget {
  final String projectId;
  final List<WorkItem> filteredItems;

  const ListTreeTab({
    super.key,
    required this.projectId,
    required this.filteredItems,
  });

  @override
  ConsumerState<ListTreeTab> createState() => _ListTreeTabState();
}

class _ListTreeTabState extends ConsumerState<ListTreeTab> {
  String? _inlineStoryEpicId;
  final TextEditingController _inlineStoryController = TextEditingController();

  @override
  void dispose() {
    _inlineStoryController.dispose();
    super.dispose();
  }

  void _openInlineStory(String epicId) {
    final collapsed = ref.read(filterProvider).collapsedNodes;
    if (collapsed.contains(epicId)) {
      ref.read(filterProvider.notifier).toggleTreeNode(epicId);
    }
    setState(() {
      _inlineStoryEpicId = epicId;
      _inlineStoryController.clear();
    });
  }

  void _submitInlineStory(WorkItem epic) {
    final title = _inlineStoryController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final todayIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final created = ref
        .read(workspaceProvider.notifier)
        .createWorkItem(
          projectId: widget.projectId,
          sprintId: null,
          type: IssueType.story,
          parentId: epic.id,
          title: title,
          status: IssueStatus.backlog,
          priority: IssuePriority.medium,
          points: 1,
          dueDate: epic.dueDate ?? todayIso,
        );

    setState(() {
      _inlineStoryEpicId = null;
      _inlineStoryController.clear();
    });
    ref
        .read(navigationProvider.notifier)
        .showToast('Created story ${created.id}', undoable: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final allProjItems = ref
        .watch(workspaceProvider)
        .itemsForProject(widget.projectId);
    final filteredIds = widget.filteredItems.map((i) => i.id).toSet();
    final epicIds = allProjItems
        .where((i) => i.isEpic)
        .map((e) => e.id)
        .toSet();

    // Strict 2-level hierarchy: Epics (with child Stories) + standalone Stories.
    final roots = allProjItems
        .where(
          (i) =>
              i.isEpic ||
              (i.isStory &&
                  (i.parentId == null || !epicIds.contains(i.parentId))),
        )
        .where(
          (node) => HierarchyUtils.subtreeMatchesFilter(
            node,
            allProjItems,
            filteredIds,
          ),
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: UniformCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.uniformBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                        children: [
                          const TextSpan(text: 'List & Hierarchy Tree '),
                          TextSpan(
                            text: '(Double-click title to inline edit · Project → Epic → Story)',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => QuickCreateModal.show(
                      context,
                      presetProjectId: widget.projectId,
                      presetType: IssueType.epic,
                    ),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusSmall,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Text(
                        '+ Epic',
                        style: TextStyle(
                          fontSize: AppSizes.fontXXSmall,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () =>
                        ref.read(filterProvider.notifier).expandAllTreeNodes(),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusSmall,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Text(
                        'Expand All',
                        style: TextStyle(
                          fontSize: AppSizes.fontXXSmall,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (roots.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'No hierarchy items match the active filter.',
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              )
            else
              for (final root in roots)
                _buildRootNode(
                  context,
                  node: root,
                  allProjItems: allProjItems,
                  filteredIds: filteredIds,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildRootNode(
    BuildContext context, {
    required WorkItem node,
    required List<WorkItem> allProjItems,
    required Set<String> filteredIds,
  }) {
    final colors = context.thittamColors;
    final collapsed = ref.watch(filterProvider.select((f) => f.collapsedNodes));
    final compact = ref.watch(settingsProvider.select((s) => s.compactDensity));

    final childStories = node.isEpic
        ? allProjItems
              .where((c) => c.isStory && c.parentId == node.id)
              .where((c) => filteredIds.contains(c.id))
              .toList()
        : const <WorkItem>[];

    final hasChildren = childStories.isNotEmpty;
    final isCollapsed = collapsed.contains(node.id);
    final progress = HierarchyUtils.computeSubtreeProgress(
      node.id,
      allProjItems,
    );
    final epicPoints = node.isEpic
        ? HierarchyUtils.computeEpicPoints(node.id, allProjItems)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TreeNodeCard(
            node: node,
            hasChildren: hasChildren,
            isCollapsed: isCollapsed,
            progress: progress,
            epicPoints: epicPoints,
            compact: compact,
            onToggleCollapse: () =>
                ref.read(filterProvider.notifier).toggleTreeNode(node.id),
            onAddStory: node.isEpic ? () => _openInlineStory(node.id) : null,
          ),
          if (node.isEpic && _inlineStoryEpicId == node.id)
            Container(
              margin: const EdgeInsets.only(left: 24, top: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.elevated,
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                border: Border.all(color: colors.uniformBorder),
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  const IssueTypeIcon(type: IssueType.story, size: 14),
                  Text(
                    'NEW STORY',
                    style: context.typography.monoMicro.copyWith(
                      color: colors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    height: 32,
                    child: TextField(
                      controller: _inlineStoryController,
                      autofocus: true,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Enter story summary...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      onSubmitted: (_) => _submitInlineStory(node),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _submitInlineStory(node),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Add Story'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _inlineStoryEpicId = null),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          if (hasChildren && !isCollapsed)
            Container(
              margin: const EdgeInsets.only(left: 24, top: 6),
              padding: const EdgeInsets.only(left: 14),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: colors.uniformBorder)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final story in childStories)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _TreeNodeCard(
                        node: story,
                        hasChildren: false,
                        isCollapsed: false,
                        progress: story.status == IssueStatus.done ? 100 : 0,
                        epicPoints: null,
                        compact: compact,
                        onToggleCollapse: () {},
                        onAddStory: null,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TreeNodeCard extends ConsumerStatefulWidget {
  final WorkItem node;
  final bool hasChildren;
  final bool isCollapsed;
  final int progress;
  final ({int done, int total})? epicPoints;
  final bool compact;
  final VoidCallback onToggleCollapse;
  final VoidCallback? onAddStory;

  const _TreeNodeCard({
    required this.node,
    required this.hasChildren,
    required this.isCollapsed,
    required this.progress,
    required this.epicPoints,
    required this.compact,
    required this.onToggleCollapse,
    required this.onAddStory,
  });

  @override
  ConsumerState<_TreeNodeCard> createState() => _TreeNodeCardState();
}

class _TreeNodeCardState extends ConsumerState<_TreeNodeCard> {
  bool _editingTitle = false;
  late TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.node.title);
  }

  @override
  void didUpdateWidget(covariant _TreeNodeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.title != widget.node.title && !_editingTitle) {
      _titleController.text = widget.node.title;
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
    if (trimmed.isNotEmpty && trimmed != widget.node.title) {
      final changed = ref
          .read(workspaceProvider.notifier)
          .updateWorkItem(widget.node.copyWith(title: trimmed));
      if (changed) {
        ref
            .read(navigationProvider.notifier)
            .showToast('Updated ${widget.node.id}', undoable: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final errorScheme = Theme.of(context).colorScheme;
    final workspace = ref.watch(workspaceProvider);
    final isBlocked =
        widget.node.isStory && workspace.isItemBlocked(widget.node);
    final hasAc =
        widget.node.isStory && widget.node.acceptanceCriteria.isNotEmpty;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: widget.compact ? AppSizes.compactRowVerticalPadding : 9,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        border: Border.all(color: colors.uniformBorder),
      ),
      child: Row(
        children: [
          if (widget.hasChildren)
            InkWell(
              onTap: widget.onToggleCollapse,
              borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
              child: SizedBox(
                width: 22,
                height: 22,
                child: Icon(
                  widget.isCollapsed
                      ? Icons.chevron_right_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: colors.textMuted,
                ),
              ),
            )
          else
            const SizedBox(width: 22),
          const SizedBox(width: 6),
          IssueTypeIcon(type: widget.node.type, size: 15),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => ref
                .read(navigationProvider.notifier)
                .openIssueDrawer(widget.node.id),
            child: Text(
              widget.node.id,
              style: context.typography.monoSmall.copyWith(
                color: colors.textMuted,
              ),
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
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                    onSubmitted: (_) => _commitTitle(),
                    onTapOutside: (_) => _commitTitle(),
                  )
                : GestureDetector(
                    onDoubleTap: () => setState(() {
                      _titleController.text = widget.node.title;
                      _editingTitle = true;
                    }),
                    child: InkWell(
                      onTap: () => ref
                          .read(navigationProvider.notifier)
                          .openIssueDrawer(widget.node.id),
                      child: Text(
                        widget.node.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          fontWeight: FontWeight.w600,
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
                'AC ${widget.node.completedCriteriaCount}/${widget.node.acceptanceCriteria.length}',
                style: context.typography.monoMicro.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(width: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (widget.hasChildren && !Responsive.isMobile(context))
                SizedBox(
                  width: 96,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: AppSizes.progressBarHeight,
                          decoration: BoxDecoration(
                            color: colors.elevated,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusMax,
                            ),
                            border: Border.all(color: colors.uniformBorder),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (widget.progress / 100).clamp(
                              0.0,
                              1.0,
                            ),
                            child: Container(color: AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${widget.progress}%',
                        style: context.typography.monoMicro.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                  border: Border.all(color: colors.uniformBorder),
                ),
                child: Text(
                  widget.epicPoints != null
                      ? '${widget.epicPoints!.done}/${widget.epicPoints!.total}p'
                      : '${widget.node.points}p',
                  style: context.typography.monoMicro.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AppDropdown<IssueStatus>(
                compact: true,
                value: widget.node.status,
                options: IssueStatus.values
                    .map((s) => AppDropdownOption(value: s, label: s.label))
                    .toList(),
                onChanged: (v) {
                  final changed = ref
                      .read(workspaceProvider.notifier)
                      .updateWorkItem(widget.node.copyWith(status: v));
                  if (changed) {
                    ref
                        .read(navigationProvider.notifier)
                        .showToast('Updated ${widget.node.id}', undoable: true);
                  }
                },
              ),
              if (widget.onAddStory != null)
                InkWell(
                  onTap: widget.onAddStory,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                      border: Border.all(color: colors.uniformBorder),
                    ),
                    child: Text(
                      '+ Story',
                      style: TextStyle(
                        fontSize: AppSizes.fontXXSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
