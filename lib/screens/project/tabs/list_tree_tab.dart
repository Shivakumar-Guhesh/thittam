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
  String? _inlineChildParentId;
  IssueType _inlineChildType = IssueType.subTask;
  final TextEditingController _inlineChildController = TextEditingController();

  @override
  void dispose() {
    _inlineChildController.dispose();
    super.dispose();
  }

  void _openInlineChild(String parentId, IssueType defaultType) {
    final collapsed = ref.read(filterProvider).collapsedNodes;
    if (collapsed.contains(parentId)) {
      ref.read(filterProvider.notifier).toggleTreeNode(parentId);
    }
    setState(() {
      _inlineChildParentId = parentId;
      _inlineChildType = defaultType;
      _inlineChildController.clear();
    });
  }

  void _submitInlineChild(WorkItem parent) {
    final title = _inlineChildController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final todayIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final created = ref
        .read(workspaceProvider.notifier)
        .createWorkItem(
          projectId: widget.projectId,
          sprintId: parent.sprintId,
          type: _inlineChildType,
          parentId: parent.id,
          title: title,
          status: IssueStatus.todo,
          priority: IssuePriority.medium,
          points: 1,
          dueDate: parent.dueDate ?? todayIso,
        );

    setState(() {
      _inlineChildParentId = null;
      _inlineChildController.clear();
    });
    ref
        .read(navigationProvider.notifier)
        .showToast('Created child ${created.id}', undoable: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final allProjItems = ref
        .watch(workspaceProvider)
        .itemsForProject(widget.projectId);
    final filteredIds = widget.filteredItems.map((i) => i.id).toSet();
    final roots = allProjItems
        .where(
          (i) =>
              i.parentId == null ||
              !allProjItems.any((p) => p.id == i.parentId),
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
                            text: '(Double-click title to inline edit · Epic → Story → Task → Sub-task)',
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
                _buildNodeSubtree(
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

  Widget _buildNodeSubtree(
    BuildContext context, {
    required WorkItem node,
    required List<WorkItem> allProjItems,
    required Set<String> filteredIds,
  }) {
    final colors = context.thittamColors;
    final collapsed = ref.watch(filterProvider.select((f) => f.collapsedNodes));
    final compact = ref.watch(settingsProvider.select((s) => s.compactDensity));

    final children = allProjItems
        .where((c) => c.parentId == node.id)
        .where(
          (c) =>
              HierarchyUtils.subtreeMatchesFilter(c, allProjItems, filteredIds),
        )
        .toList();
    final hasChildren = children.isNotEmpty;
    final isCollapsed = collapsed.contains(node.id);
    final progress = HierarchyUtils.computeSubtreeProgress(
      node.id,
      allProjItems,
    );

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
            compact: compact,
            onToggleCollapse: () =>
                ref.read(filterProvider.notifier).toggleTreeNode(node.id),
            onAddChild: () =>
                _openInlineChild(node.id, node.type.suggestedChildType),
          ),
          if (_inlineChildParentId == node.id)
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
                  AppDropdown<IssueType>(
                    compact: true,
                    backgroundColor: colors.surface,
                    value: _inlineChildType,
                    textStyle: context.typography.monoSmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    options: IssueType.values
                        .map(
                          (t) => AppDropdownOption(
                            value: t,
                            label: t.label,
                            leading: IssueTypeIcon(type: t, size: 12),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _inlineChildType = v),
                  ),
                  SizedBox(
                    width: 240,
                    height: 32,
                    child: TextField(
                      controller: _inlineChildController,
                      autofocus: true,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Enter child issue summary...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      onSubmitted: (_) => _submitInlineChild(node),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _submitInlineChild(node),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text('Add'),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => _inlineChildParentId = null),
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
                  for (final child in children)
                    _buildNodeSubtree(
                      context,
                      node: child,
                      allProjItems: allProjItems,
                      filteredIds: filteredIds,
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
  final bool compact;
  final VoidCallback onToggleCollapse;
  final VoidCallback onAddChild;

  const _TreeNodeCard({
    required this.node,
    required this.hasChildren,
    required this.isCollapsed,
    required this.progress,
    required this.compact,
    required this.onToggleCollapse,
    required this.onAddChild,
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

    return UniformCard(
      onTap: () =>
          ref.read(navigationProvider.notifier).openIssueDrawer(widget.node.id),
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: widget.compact ? AppSizes.compactRowVerticalPadding : 10,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: widget.hasChildren ? widget.onToggleCollapse : null,
            borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
            child: Opacity(
              opacity: widget.hasChildren ? 1.0 : 0.3,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: widget.hasChildren
                    ? BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusXSmall,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      )
                    : null,
                child: Text(
                  widget.hasChildren ? (widget.isCollapsed ? '▸' : '▾') : '•',
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IssueTypeIcon(type: widget.node.type, size: 16),
          const SizedBox(width: 8),
          Text(
            widget.node.id,
            style: context.typography.monoMedium.copyWith(
              color: colors.textMuted,
            ),
          ),
          const SizedBox(width: 8),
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
                  '${widget.node.points}p',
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
              InkWell(
                onTap: widget.onAddChild,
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
                    '+ Child',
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
