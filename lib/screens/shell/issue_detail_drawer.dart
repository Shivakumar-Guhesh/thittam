import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../models/work_item.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/issue_type_icon.dart';
import '../../shared/widgets/status_pill.dart';
import '../../shared/widgets/tier_badge.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class IssueDetailDrawer extends ConsumerStatefulWidget {
  final String issueId;

  const IssueDetailDrawer({super.key, required this.issueId});

  @override
  ConsumerState<IssueDetailDrawer> createState() => _IssueDetailDrawerState();
}

class _IssueDetailDrawerState extends ConsumerState<IssueDetailDrawer> {
  late final TextEditingController _titleController;
  late final TextEditingController _pointsController;
  late final TextEditingController _labelsController;
  late final TextEditingController _descController;
  late final TextEditingController _quickChildController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _pointsController = TextEditingController();
    _labelsController = TextEditingController();
    _descController = TextEditingController();
    _quickChildController = TextEditingController();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant IssueDetailDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.issueId != widget.issueId) {
      _syncControllers();
    }
  }

  void _syncControllers() {
    final item = ref.read(workspaceProvider).itemById(widget.issueId);
    if (item == null) return;
    _titleController.text = item.title;
    _pointsController.text = item.points.toString();
    _labelsController.text = item.labels.join(', ');
    _descController.text = item.description;
    _quickChildController.clear();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pointsController.dispose();
    _labelsController.dispose();
    _descController.dispose();
    _quickChildController.dispose();
    super.dispose();
  }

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
      final hh = local.hour.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return '$y-$m-$d $hh:$mm';
    }
    final raw = value.toString().trim();
    return raw.isEmpty ? '—' : raw;
  }

  void _saveItem(WorkItem updated) {
    final changed = ref
        .read(workspaceProvider.notifier)
        .updateWorkItem(updated);
    if (changed) {
      ref
          .read(navigationProvider.notifier)
          .showToast('Updated ${updated.id}', undoable: true);
    }
  }

  Future<void> _pickDueDate(WorkItem item) async {
    final initial = DateTime.tryParse(item.dueDate ?? '') ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      _saveItem(item.copyWith(dueDate: '${picked.year}-$m-$d'));
    }
  }

  void _addChildIssue(WorkItem parent) {
    final title = _quickChildController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final todayIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final created = ref
        .read(workspaceProvider.notifier)
        .createWorkItem(
          projectId: parent.projectId,
          sprintId: parent.sprintId,
          type: parent.type.suggestedChildType,
          parentId: parent.id,
          title: title,
          status: IssueStatus.todo,
          priority: IssuePriority.medium,
          points: 1,
          dueDate: parent.dueDate ?? todayIso,
        );
    _quickChildController.clear();
    ref
        .read(navigationProvider.notifier)
        .showToast('Added child ${created.id}', undoable: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;

    ref.listen<WorkItem?>(
      workspaceProvider.select((w) => w.itemById(widget.issueId)),
      (_, next) {
        if (next == null) return;
        if (_titleController.text != next.title) {
          _titleController.text = next.title;
        }
        final ptsText = next.points.toString();
        if (_pointsController.text != ptsText) {
          _pointsController.text = ptsText;
        }
        final labelsText = next.labels.join(', ');
        if (_labelsController.text != labelsText) {
          _labelsController.text = labelsText;
        }
        if (_descController.text != next.description) {
          _descController.text = next.description;
        }
      },
    );

    final workspace = ref.watch(workspaceProvider);
    final item = workspace.itemById(widget.issueId);

    if (item == null) return const SizedBox.shrink();

    final proj = workspace.projectById(item.projectId);
    final projectSprints = workspace.sprintsForProject(item.projectId);
    final parent = item.parentId != null
        ? workspace.itemById(item.parentId!)
        : null;
    final children = workspace.items
        .where((i) => i.parentId == item.id)
        .toList();
    final possibleParents = workspace.items
        .where((i) => i.projectId == item.projectId && i.id != item.id)
        .toList();

    final doneCount = children
        .where((c) => c.status == IssueStatus.done)
        .length;
    final inProgCount = children
        .where(
          (c) =>
              c.status == IssueStatus.inProgress ||
              c.status == IssueStatus.review,
        )
        .length;
    final donePct = children.isEmpty
        ? 0
        : ((doneCount / children.length) * 100).round();
    final inProgPct = children.isEmpty
        ? 0
        : ((inProgCount / children.length) * 100).round();

    return Material(
      color: colors.surface,
      child: Container(
        width: AppSizes.detailDrawerMaxWidth,
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(left: BorderSide(color: colors.uniformBorder)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4D000000),
              blurRadius: 28,
              offset: Offset(-8, 0),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.uniformBorder)),
              ),
              child: Row(
                children: [
                  TierBadge(type: item.type),
                  const SizedBox(width: 8),
                  Text(
                    item.id,
                    style: context.typography.monoMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (proj != null) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '· ${proj.name}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    'Auto-saves inline',
                    style: context.typography.monoMicro.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => ref
                        .read(navigationProvider.notifier)
                        .closeIssueDrawer(),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusMedium,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const _DrawerFieldLabel('SUMMARY (INLINE)'),
                  TextField(
                    controller: _titleController,
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                    onSubmitted: (val) {
                      if (val.trim().isNotEmpty) {
                        _saveItem(item.copyWith(title: val.trim()));
                      }
                    },
                    onEditingComplete: () {
                      final val = _titleController.text.trim();
                      if (val.isNotEmpty && val != item.title) {
                        _saveItem(item.copyWith(title: val));
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Status, Priority, Story Points
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('STATUS'),
                            AppDropdown<IssueStatus>(
                              expanded: true,
                              value: item.status,
                              options: IssueStatus.values
                                  .map(
                                    (s) => AppDropdownOption(
                                      value: s,
                                      label: s.label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  _saveItem(item.copyWith(status: v)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('PRIORITY'),
                            AppDropdown<IssuePriority>(
                              expanded: true,
                              value: item.priority,
                              options: IssuePriority.values
                                  .map(
                                    (p) => AppDropdownOption(
                                      value: p,
                                      label: p.label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  _saveItem(item.copyWith(priority: v)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('STORY POINTS'),
                            TextField(
                              controller: _pointsController,
                              keyboardType: TextInputType.number,
                              style: context.typography.monoMedium,
                              onSubmitted: (v) {
                                _saveItem(
                                  item.copyWith(points: int.tryParse(v) ?? 0),
                                );
                              },
                              onEditingComplete: () {
                                final pts =
                                    int.tryParse(_pointsController.text) ?? 0;
                                if (pts != item.points) {
                                  _saveItem(item.copyWith(points: pts));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Issue Type, Sprint, Due Date
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('ISSUE TYPE'),
                            AppDropdown<IssueType>(
                              expanded: true,
                              value: item.type,
                              options: IssueType.values
                                  .map(
                                    (t) => AppDropdownOption(
                                      value: t,
                                      label: t.label,
                                      leading: IssueTypeIcon(type: t, size: 12),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  _saveItem(item.copyWith(type: v)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('SPRINT'),
                            AppDropdown<String?>(
                              expanded: true,
                              value:
                                  projectSprints.any(
                                    (s) => s.id == item.sprintId,
                                  )
                                  ? item.sprintId
                                  : null,
                              options: [
                                const AppDropdownOption<String?>(
                                  value: null,
                                  label: 'Backlog',
                                ),
                                ...projectSprints.map(
                                  (s) => AppDropdownOption<String?>(
                                    value: s.id,
                                    label: s.name,
                                  ),
                                ),
                              ],
                              onChanged: (v) => _saveItem(
                                item.copyWith(
                                  sprintId: v,
                                  clearSprintId: v == null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('DUE DATE'),
                            InkWell(
                              onTap: () => _pickDueDate(item),
                              child: Container(
                                height: AppSizes.inputHeight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.elevated,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMedium,
                                  ),
                                  border: Border.all(
                                    color: colors.uniformBorder,
                                  ),
                                ),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  item.dueDate ?? 'Pick date',
                                  overflow: TextOverflow.ellipsis,
                                  style: context.typography.monoSmall.copyWith(
                                    color: item.dueDate != null
                                        ? colors.textPrimary
                                        : colors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Parent / Epic Link
                  const _DrawerFieldLabel('PARENT / EPIC'),
                  AppDropdown<String?>(
                    expanded: true,
                    value: possibleParents.any((p) => p.id == item.parentId)
                        ? item.parentId
                        : null,
                    options: [
                      const AppDropdownOption<String?>(
                        value: null,
                        label: 'None (Top-Level Root)',
                      ),
                      ...possibleParents.map(
                        (p) => AppDropdownOption<String?>(
                          value: p.id,
                          label: '${p.id} — ${p.title}',
                          leading: IssueTypeIcon(type: p.type, size: 12),
                        ),
                      ),
                    ],
                    onChanged: (v) => _saveItem(
                      item.copyWith(parentId: v, clearParentId: v == null),
                    ),
                  ),
                  if (parent != null) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => ref
                          .read(navigationProvider.notifier)
                          .openIssueDrawer(parent.id),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IssueTypeIcon(type: parent.type, size: 12),
                          const SizedBox(width: 5),
                          Text(
                            'Open parent ${parent.id} →',
                            style: TextStyle(
                              fontSize: AppSizes.fontXXSmall,
                              color: colors.textSecondary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // Labels / Tags
                  const _DrawerFieldLabel('LABELS / TAGS (COMMA-SEPARATED)'),
                  TextField(
                    controller: _labelsController,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g., sprint, ui, local-first',
                    ),
                    onSubmitted: (v) {
                      final parsed = v
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();
                      _saveItem(item.copyWith(labels: parsed));
                    },
                  ),
                  if (item.labels.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: item.labels
                          .map(
                            (lbl) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.elevated,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusXSmall,
                                ),
                                border: Border.all(color: colors.uniformBorder),
                              ),
                              child: Text(
                                '#$lbl',
                                style: context.typography.monoMicro,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 14),

                  // Description
                  const _DrawerFieldLabel('DESCRIPTION (INLINE)'),
                  TextField(
                    controller: _descController,
                    maxLines: 4,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textPrimary,
                      height: 1.45,
                    ),
                    onEditingComplete: () {
                      if (_descController.text != item.description) {
                        _saveItem(
                          item.copyWith(description: _descController.text),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Auto-captured Event Timestamps
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusMedium,
                      ),
                      border: Border.all(color: colors.uniformBorder),
                    ),
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        _EventStamp(
                          label: 'CREATED',
                          value: _formatTimestamp(item.createdAt),
                        ),
                        _EventStamp(
                          label: 'UPDATED',
                          value: _formatTimestamp(item.updatedAt),
                        ),
                        if (item.startedAt != null)
                          _EventStamp(
                            label: 'STARTED',
                            value: _formatTimestamp(item.startedAt),
                          ),
                        if (item.closedAt != null)
                          _EventStamp(
                            label: 'CLOSED',
                            value: _formatTimestamp(item.closedAt),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Child Issues + Segmented Progress Bar + Quick Add
                  Container(
                    padding: const EdgeInsets.only(top: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: colors.uniformBorder),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'CHILD ISSUES (${children.length})',
                              style: TextStyle(
                                fontSize: AppSizes.fontXXSmall,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                color: colors.textMuted,
                              ),
                            ),
                            Text(
                              '$donePct% done',
                              style: context.typography.monoSmall,
                            ),
                          ],
                        ),
                        if (children.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            height: AppSizes.progressBarThickHeight,
                            decoration: BoxDecoration(
                              color: colors.elevated,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMax,
                              ),
                              border: Border.all(color: colors.uniformBorder),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Row(
                              children: [
                                if (donePct > 0)
                                  Flexible(
                                    flex: donePct,
                                    child: Container(
                                      color: AppColors.statusDone,
                                    ),
                                  ),
                                if (inProgPct > 0)
                                  Flexible(
                                    flex: inProgPct,
                                    child: Container(
                                      color: AppColors.statusInProgress,
                                    ),
                                  ),
                                if (100 - donePct - inProgPct > 0)
                                  Spacer(flex: 100 - donePct - inProgPct),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        ...children.map(
                          (child) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: InkWell(
                              onTap: () => ref
                                  .read(navigationProvider.notifier)
                                  .openIssueDrawer(child.id),
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMedium,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colors.elevated,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMedium,
                                  ),
                                  border: Border.all(
                                    color: colors.uniformBorder,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    IssueTypeIcon(type: child.type, size: 14),
                                    const SizedBox(width: 8),
                                    Text(
                                      child.id,
                                      style: context.typography.monoSmall
                                          .copyWith(color: colors.textMuted),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        child.title,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: AppSizes.fontXSmall,
                                          fontWeight: FontWeight.w500,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusPill(status: child.status),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _quickChildController,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  color: colors.textPrimary,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '+ Add a child issue...',
                                ),
                                onSubmitted: (_) => _addChildIssue(item),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _addChildIssue(item),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: colors.elevated.withValues(alpha: 0.45),
                border: Border(top: BorderSide(color: colors.uniformBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      ref
                          .read(workspaceProvider.notifier)
                          .deleteWorkItem(item.id);
                      ref.read(navigationProvider.notifier).closeIssueDrawer();
                      ref
                          .read(navigationProvider.notifier)
                          .showToast('Deleted ${item.id}', undoable: true);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      backgroundColor: colors.elevated,
                    ),
                    child: const Text('Delete Issue'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final trimmedTitle = _titleController.text.trim();
                      final pts = int.tryParse(_pointsController.text) ?? 0;
                      final labels = _labelsController.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();
                      final updated = item.copyWith(
                        title: trimmedTitle.isNotEmpty
                            ? trimmedTitle
                            : item.title,
                        points: pts,
                        labels: labels,
                        description: _descController.text,
                      );
                      final changed = ref
                          .read(workspaceProvider.notifier)
                          .updateWorkItem(updated);
                      ref.read(navigationProvider.notifier).closeIssueDrawer();
                      if (changed) {
                        ref
                            .read(navigationProvider.notifier)
                            .showToast('Updated ${item.id}', undoable: true);
                      }
                    },
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerFieldLabel extends StatelessWidget {
  final String text;
  const _DrawerFieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppSizes.fontMicro,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: context.thittamColors.textMuted,
        ),
      ),
    );
  }
}

class _EventStamp extends StatelessWidget {
  final String label;
  final String value;

  const _EventStamp({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.typography.monoMicro.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
