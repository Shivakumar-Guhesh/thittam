import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../models/work_item.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/utils/hierarchy_utils.dart';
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
  late final TextEditingController _techNotesController;
  late final TextEditingController _quickChildController;
  late final TextEditingController _newCriterionController;
  late final TextEditingController _newReferenceController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _pointsController = TextEditingController();
    _labelsController = TextEditingController();
    _descController = TextEditingController();
    _techNotesController = TextEditingController();
    _quickChildController = TextEditingController();
    _newCriterionController = TextEditingController();
    _newReferenceController = TextEditingController();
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
    _techNotesController.text = item.technicalNotes;
    _quickChildController.clear();
    _newCriterionController.clear();
    _newReferenceController.clear();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pointsController.dispose();
    _labelsController.dispose();
    _descController.dispose();
    _techNotesController.dispose();
    _quickChildController.dispose();
    _newCriterionController.dispose();
    _newReferenceController.dispose();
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

  Future<void> _pickDate(WorkItem item, {required bool isStart}) async {
    final existing = isStart ? item.startDate : item.dueDate;
    final initial = DateTime.tryParse(existing ?? '') ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      final formatted = '${picked.year}-$m-$d';
      _saveItem(
        isStart
            ? item.copyWith(startDate: formatted)
            : item.copyWith(dueDate: formatted),
      );
    }
  }

  void _addChildStory(WorkItem epic) {
    final title = _quickChildController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final todayIso =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final created = ref
        .read(workspaceProvider.notifier)
        .createWorkItem(
          projectId: epic.projectId,
          sprintId: null,
          type: IssueType.story,
          parentId: epic.id,
          title: title,
          status: IssueStatus.backlog,
          priority: IssuePriority.medium,
          points: 1,
          dueDate: epic.dueDate ?? todayIso,
        );
    _quickChildController.clear();
    ref
        .read(navigationProvider.notifier)
        .showToast('Added story ${created.id}', undoable: true);
  }

  void _addAcceptanceCriterion(WorkItem item) {
    final text = _newCriterionController.text.trim();
    if (text.isEmpty) return;
    final updatedList = [
      ...item.acceptanceCriteria,
      AcceptanceCriterion(text: text),
    ];
    _newCriterionController.clear();
    _saveItem(item.copyWith(acceptanceCriteria: updatedList));
  }

  void _toggleCriterion(WorkItem item, int index, bool done) {
    final updatedList = [
      for (var i = 0; i < item.acceptanceCriteria.length; i++)
        i == index
            ? item.acceptanceCriteria[i].copyWith(done: done)
            : item.acceptanceCriteria[i],
    ];
    _saveItem(item.copyWith(acceptanceCriteria: updatedList));
  }

  void _removeCriterion(WorkItem item, int index) {
    final updatedList = [
      for (var i = 0; i < item.acceptanceCriteria.length; i++)
        if (i != index) item.acceptanceCriteria[i],
    ];
    _saveItem(item.copyWith(acceptanceCriteria: updatedList));
  }

  void _addReference(WorkItem item) {
    final refText = _newReferenceController.text.trim();
    if (refText.isEmpty) return;
    if (item.references.contains(refText)) {
      _newReferenceController.clear();
      return;
    }
    _newReferenceController.clear();
    _saveItem(item.copyWith(references: [...item.references, refText]));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final errorScheme = Theme.of(context).colorScheme;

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
        if (_techNotesController.text != next.technicalNotes) {
          _techNotesController.text = next.technicalNotes;
        }
      },
    );

    final workspace = ref.watch(workspaceProvider);
    final item = workspace.itemById(widget.issueId);

    if (item == null) return const SizedBox.shrink();

    final proj = workspace.projectById(item.projectId);
    final allProjItems = workspace.itemsForProject(item.projectId);
    final projectSprints = workspace.sprintsForProject(item.projectId);
    final projectEpics = workspace.epicsForProject(item.projectId);
    final projectStories = workspace.storiesForProject(item.projectId);

    final parent = item.parentId != null
        ? workspace.itemById(item.parentId!)
        : null;
    final childStories = item.isEpic
        ? projectStories.where((s) => s.parentId == item.id).toList()
        : const <WorkItem>[];

    final epicPoints = item.isEpic
        ? HierarchyUtils.computeEpicPoints(item.id, allProjItems)
        : null;
    final doneCount = childStories
        .where((c) => c.status == IssueStatus.done)
        .length;
    final inProgCount = childStories
        .where(
          (c) =>
              c.status == IssueStatus.inProgress ||
              c.status == IssueStatus.review,
        )
        .length;
    final donePct = childStories.isEmpty
        ? 0
        : ((doneCount / childStories.length) * 100).round();
    final inProgPct = childStories.isEmpty
        ? 0
        : ((inProgCount / childStories.length) * 100).round();

    final unresolvedBlockers = workspace.unresolvedBlockersFor(item);
    final downstreamDependents = workspace.dependentsOf(item.id);
    final eligibleBlockers = projectStories
        .where(
          (s) =>
              s.id != item.id &&
              !item.dependsOn.contains(s.id) &&
              !workspace.wouldCreateDependencyCycle(item.id, s.id),
        )
        .toList();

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
                  if (item.isStory && unresolvedBlockers.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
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
                  ],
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

                  // Status, Priority, (Story Points for Story / Issue Type for Epic)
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
                        child: item.isStory
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _DrawerFieldLabel('STORY POINTS'),
                                  TextField(
                                    controller: _pointsController,
                                    keyboardType: TextInputType.number,
                                    style: context.typography.monoMedium,
                                    onSubmitted: (v) {
                                      _saveItem(
                                        item.copyWith(
                                          points: int.tryParse(v) ?? 0,
                                        ),
                                      );
                                    },
                                    onEditingComplete: () {
                                      final pts =
                                          int.tryParse(
                                            _pointsController.text,
                                          ) ??
                                          0;
                                      if (pts != item.points) {
                                        _saveItem(item.copyWith(points: pts));
                                      }
                                    },
                                  ),
                                ],
                              )
                            : Column(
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
                                            leading: IssueTypeIcon(
                                              type: t,
                                              size: 12,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        _saveItem(item.copyWith(type: v)),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (item.isStory) ...[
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
                                        leading: IssueTypeIcon(
                                          type: t,
                                          size: 12,
                                        ),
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
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Start Date & Due Date
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _DrawerFieldLabel('START DATE'),
                            _DatePickerField(
                              value: item.startDate,
                              placeholder: 'Pick start',
                              onTap: () => _pickDate(item, isStart: true),
                              onClear: item.startDate != null
                                  ? () => _saveItem(
                                      item.copyWith(clearStartDate: true),
                                    )
                                  : null,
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
                            _DatePickerField(
                              value: item.dueDate,
                              placeholder: 'Pick due date',
                              onTap: () => _pickDate(item, isStart: false),
                              onClear: item.dueDate != null
                                  ? () => _saveItem(
                                      item.copyWith(clearDueDate: true),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Parent Epic (Stories only)
                  if (item.isStory) ...[
                    const _DrawerFieldLabel('PARENT EPIC'),
                    AppDropdown<String?>(
                      expanded: true,
                      value: projectEpics.any((e) => e.id == item.parentId)
                          ? item.parentId
                          : null,
                      options: [
                        const AppDropdownOption<String?>(
                          value: null,
                          label: 'None (Standalone Story)',
                        ),
                        ...projectEpics.map(
                          (e) => AppDropdownOption<String?>(
                            value: e.id,
                            label: '${e.id} — ${e.title}',
                            leading: const IssueTypeIcon(
                              type: IssueType.epic,
                              size: 12,
                            ),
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
                            const IssueTypeIcon(type: IssueType.epic, size: 12),
                            const SizedBox(width: 5),
                            Text(
                              'Open parent epic ${parent.id} →',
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
                  ],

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

                  // Technical Notes
                  const _DrawerFieldLabel('TECHNICAL NOTES (INLINE)'),
                  TextField(
                    controller: _techNotesController,
                    maxLines: 3,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textPrimary,
                      height: 1.45,
                    ),
                    decoration: const InputDecoration(
                      hintText:
                          'Implementation notes, schema changes, edge cases...',
                    ),
                    onEditingComplete: () {
                      if (_techNotesController.text != item.technicalNotes) {
                        _saveItem(
                          item.copyWith(
                            technicalNotes: _techNotesController.text,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Acceptance Criteria (Stories only)
                  if (item.isStory) ...[
                    _SectionContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _DrawerFieldLabel(
                                'ACCEPTANCE CRITERIA (${item.completedCriteriaCount}/${item.acceptanceCriteria.length})',
                              ),
                              if (item.acceptanceCriteria.isNotEmpty)
                                Text(
                                  '${((item.completedCriteriaCount / item.acceptanceCriteria.length) * 100).round()}% met',
                                  style: context.typography.monoMicro.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          for (
                            var idx = 0;
                            idx < item.acceptanceCriteria.length;
                            idx++
                          )
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.elevated,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMedium,
                                ),
                                border: Border.all(color: colors.uniformBorder),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: item.acceptanceCriteria[idx].done,
                                    visualDensity: VisualDensity.compact,
                                    onChanged: (v) {
                                      if (v != null) {
                                        _toggleCriterion(item, idx, v);
                                      }
                                    },
                                  ),
                                  Expanded(
                                    child: Text(
                                      item.acceptanceCriteria[idx].text,
                                      style: TextStyle(
                                        fontSize: AppSizes.fontXSmall,
                                        color: item.acceptanceCriteria[idx].done
                                            ? colors.textMuted
                                            : colors.textPrimary,
                                        decoration:
                                            item.acceptanceCriteria[idx].done
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _removeCriterion(item, idx),
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: 14,
                                      color: colors.textMuted,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _newCriterionController,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontXSmall,
                                    color: colors.textPrimary,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '+ Add acceptance criterion...',
                                  ),
                                  onSubmitted: (_) =>
                                      _addAcceptanceCriterion(item),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () => _addAcceptanceCriterion(item),
                                child: const Text('Add'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Depends On (Blockers) & Downstream Blocks
                    _SectionContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _DrawerFieldLabel(
                            'DEPENDS ON (BLOCKERS · ${item.dependsOn.length})',
                          ),
                          if (unresolvedBlockers.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: errorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMedium,
                                ),
                              ),
                              child: Text(
                                'Blocked by ${unresolvedBlockers.length} unfinished ${unresolvedBlockers.length == 1 ? 'story' : 'stories'}.',
                                style: TextStyle(
                                  fontSize: AppSizes.fontXXSmall,
                                  fontWeight: FontWeight.w600,
                                  color: errorScheme.error,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          for (final depId in item.dependsOn)
                            Builder(
                              builder: (context) {
                                final dep = workspace.itemById(depId);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: InkWell(
                                    onTap: dep != null
                                        ? () => ref
                                              .read(navigationProvider.notifier)
                                              .openIssueDrawer(dep.id)
                                        : null,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusMedium,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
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
                                      child: Row(
                                        children: [
                                          const IssueTypeIcon(
                                            type: IssueType.story,
                                            size: 13,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            depId,
                                            style: context.typography.monoSmall
                                                .copyWith(
                                                  color: colors.textMuted,
                                                ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              dep?.title ?? 'Unknown story',
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: AppSizes.fontXSmall,
                                                color: colors.textPrimary,
                                              ),
                                            ),
                                          ),
                                          if (dep != null) ...[
                                            const SizedBox(width: 6),
                                            StatusPill(status: dep.status),
                                          ],
                                          const SizedBox(width: 4),
                                          InkWell(
                                            onTap: () => _saveItem(
                                              item.copyWith(
                                                dependsOn: item.dependsOn
                                                    .where((id) => id != depId)
                                                    .toList(),
                                              ),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                Icons.close_rounded,
                                                size: 14,
                                                color: colors.textMuted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (eligibleBlockers.isNotEmpty)
                            AppDropdown<String?>(
                              expanded: true,
                              value: null,
                              options: [
                                const AppDropdownOption<String?>(
                                  value: null,
                                  label: '+ Add blocker story...',
                                ),
                                ...eligibleBlockers.map(
                                  (s) => AppDropdownOption<String?>(
                                    value: s.id,
                                    label: '${s.id} — ${s.title}',
                                    leading: const IssueTypeIcon(
                                      type: IssueType.story,
                                      size: 12,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null &&
                                    !item.dependsOn.contains(val)) {
                                  _saveItem(
                                    item.copyWith(
                                      dependsOn: [...item.dependsOn, val],
                                    ),
                                  );
                                }
                              },
                            ),
                          if (downstreamDependents.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _DrawerFieldLabel(
                              'BLOCKS (DOWNSTREAM · ${downstreamDependents.length})',
                            ),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: downstreamDependents.map((dep) {
                                return InkWell(
                                  onTap: () => ref
                                      .read(navigationProvider.notifier)
                                      .openIssueDrawer(dep.id),
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.radiusSmall,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.elevated,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusSmall,
                                      ),
                                      border: Border.all(
                                        color: colors.uniformBorder,
                                      ),
                                    ),
                                    child: Text(
                                      '${dep.id} · ${dep.title}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.typography.monoMicro
                                          .copyWith(color: colors.textPrimary),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // References / Links
                  _SectionContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DrawerFieldLabel(
                          'REFERENCES / LINKS (${item.references.length})',
                        ),
                        if (item.references.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: item.references.map((refStr) {
                              return Chip(
                                label: Text(
                                  refStr,
                                  style: context.typography.monoMicro,
                                ),
                                onDeleted: () => _saveItem(
                                  item.copyWith(
                                    references: item.references
                                        .where((r) => r != refStr)
                                        .toList(),
                                  ),
                                ),
                                visualDensity: VisualDensity.compact,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _newReferenceController,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  color: colors.textPrimary,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '+ Add file path, doc, or URL...',
                                ),
                                onSubmitted: (_) => _addReference(item),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => _addReference(item),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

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

                  // Child Stories + Segmented Progress Bar + Quick Add (Epics only)
                  if (item.isEpic) ...[
                    const SizedBox(height: 18),
                    _SectionContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'CHILD STORIES (${childStories.length})',
                                style: TextStyle(
                                  fontSize: AppSizes.fontXXSmall,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                  color: colors.textMuted,
                                ),
                              ),
                              Text(
                                '${epicPoints?.done ?? 0}/${epicPoints?.total ?? 0} pts · $donePct% done',
                                style: context.typography.monoSmall,
                              ),
                            ],
                          ),
                          if (childStories.isNotEmpty) ...[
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
                          ...childStories.map((child) {
                            final childBlocked = workspace.isItemBlocked(child);
                            return Padding(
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
                                      if (childBlocked) ...[
                                        const SizedBox(width: 6),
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
                                            'BLK',
                                            style: context.typography.monoMicro
                                                .copyWith(
                                                  color: errorScheme.error,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(width: 6),
                                      Text(
                                        '${child.points}p',
                                        style: context.typography.monoMicro
                                            .copyWith(
                                              color: colors.textSecondary,
                                            ),
                                      ),
                                      const SizedBox(width: 8),
                                      StatusPill(status: child.status),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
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
                                    hintText: '+ Add a story...',
                                  ),
                                  onSubmitted: (_) => _addChildStory(item),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () => _addChildStory(item),
                                child: const Text('Add Story'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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
                      foregroundColor: errorScheme.error,
                      backgroundColor: colors.elevated,
                    ),
                    child: Text(item.isEpic ? 'Delete Epic' : 'Delete Story'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final trimmedTitle = _titleController.text.trim();
                      final pts = item.isStory
                          ? (int.tryParse(_pointsController.text) ?? 0)
                          : 0;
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
                        technicalNotes: _techNotesController.text,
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

class _SectionContainer extends StatelessWidget {
  final Widget child;

  const _SectionContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.thittamColors.uniformBorder),
        ),
      ),
      child: child,
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DatePickerField({
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: AppSizes.inputHeight,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: colors.elevated,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(color: colors.uniformBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? placeholder,
                overflow: TextOverflow.ellipsis,
                style: context.typography.monoSmall.copyWith(
                  color: value != null ? colors.textPrimary : colors.textMuted,
                ),
              ),
            ),
            if (onClear != null)
              InkWell(
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: colors.textMuted,
                  ),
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
