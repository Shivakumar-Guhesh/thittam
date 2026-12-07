import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/enums.dart';
import '../../../models/project.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/responsive.dart';
import '../../../shared/utils/hierarchy_utils.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';

class SummaryTab extends ConsumerWidget {
  final Project project;

  const SummaryTab({super.key, required this.project});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final workspace = ref.watch(workspaceProvider);
    final pItems = workspace.itemsForProject(project.id);
    final epics = workspace.epicsForProject(project.id);
    final stories = workspace.storiesForProject(project.id);
    final totalStories = stories.length;

    final doneStories = stories
        .where((i) => i.status == IssueStatus.done)
        .toList();
    final inProgStories = stories
        .where((i) => i.status == IssueStatus.inProgress)
        .toList();
    final blockedStoriesCount = stories
        .where(
          (s) => s.status != IssueStatus.done && workspace.isItemBlocked(s),
        )
        .length;
    final totalPts = stories.fold<int>(0, (sum, i) => sum + i.points);
    final donePts = doneStories.fold<int>(0, (sum, i) => sum + i.points);
    final standaloneStoriesCount = stories
        .where(
          (s) => s.parentId == null || !epics.any((e) => e.id == s.parentId),
        )
        .length;

    final kpiCards = [
      _SummaryKpiCard(
        label: 'Stories Completed',
        value: '${doneStories.length}',
        trailing: 'of $totalStories',
      ),
      _SummaryKpiCard(
        label: 'In Progress',
        value: '${inProgStories.length}',
        trailing: 'Active stories',
        trailingMuted: true,
      ),
      _SummaryKpiCard(
        label: 'Story Points Done',
        value: '$donePts',
        trailing: 'of $totalPts pts',
      ),
      _SummaryKpiCard(
        label: 'Epics & Blockers',
        value: '${epics.length}',
        trailing: blockedStoriesCount > 0
            ? '$blockedStoriesCount blocked'
            : 'No blockers',
        trailingMuted: blockedStoriesCount == 0,
      ),
    ];

    final lifecycleCard = UniformCard(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _TimestampStat(
                label: 'CREATED',
                value: _formatTimestamp(project.createdAt),
              ),
              _TimestampStat(
                label: 'LAST UPDATED',
                value: _formatTimestamp(project.updatedAt),
              ),
              _TimestampStat(
                label: 'STATUS',
                value: project.isClosed ? 'Closed' : 'Active',
              ),
              if (project.isClosed)
                _TimestampStat(
                  label: 'CLOSED ON',
                  value: _formatTimestamp(project.closedAt),
                ),
            ],
          ),
          OutlinedButton(
            onPressed: () {
              if (project.isClosed) {
                ref.read(workspaceProvider.notifier).reopenProject(project.id);
                ref
                    .read(navigationProvider.notifier)
                    .showToast('Reopened ${project.name}', undoable: true);
              } else {
                ref.read(workspaceProvider.notifier).closeProject(project.id);
                ref
                    .read(navigationProvider.notifier)
                    .showToast('Closed ${project.name}', undoable: true);
              }
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(project.isClosed ? 'Reopen Project' : 'Close Project'),
          ),
        ],
      ),
    );

    final statusCard = UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STORY STATUS OVERVIEW',
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          for (final st in IssueStatus.values) ...[
            Builder(
              builder: (context) {
                final count = stories.where((i) => i.status == st).length;
                final pct = totalStories == 0
                    ? 0
                    : ((count / totalStories) * 100).round();
                final accent = StatusPill.accentColorFor(st);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                st.label,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          RichText(
                            text: TextSpan(
                              style: context.typography.monoMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                              children: [
                                TextSpan(text: '$count '),
                                TextSpan(
                                  text: '($pct%)',
                                  style: TextStyle(color: colors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        height: AppSizes.progressBarHeight,
                        decoration: BoxDecoration(
                          color: colors.elevated,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusMax,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (pct / 100).clamp(0.0, 1.0),
                          child: Container(color: accent),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );

    final epicsCard = UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EPIC PROGRESS',
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: colors.textMuted,
                ),
              ),
              if (standaloneStoriesCount > 0)
                Text(
                  '$standaloneStoriesCount standalone',
                  style: context.typography.monoMicro.copyWith(
                    color: colors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (epics.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No epics defined yet.',
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textMuted,
                ),
              ),
            )
          else
            for (var idx = 0; idx < epics.length; idx++) ...[
              Builder(
                builder: (context) {
                  final ep = epics[idx];
                  final pct = HierarchyUtils.computeSubtreeProgress(
                    ep.id,
                    pItems,
                  );
                  final pts = HierarchyUtils.computeEpicPoints(ep.id, pItems);
                  final childCount = stories
                      .where((s) => s.parentId == ep.id)
                      .length;
                  return InkWell(
                    onTap: () => ref
                        .read(navigationProvider.notifier)
                        .openIssueDrawer(ep.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: idx < epics.length - 1
                            ? Border(
                                bottom: BorderSide(color: colors.uniformBorder),
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const IssueTypeIcon(
                                type: IssueType.epic,
                                size: 13,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${ep.id} · ${ep.title}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontXSmall,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${pts.done}/${pts.total}p',
                                style: context.typography.monoMicro.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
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
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: (pct / 100).clamp(0.0, 1.0),
                                    child: Container(color: AppColors.primary),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$childCount stories · $pct%',
                                style: context.typography.monoMicro.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
        ],
      ),
    );

    final priorityCard = UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STORY PRIORITY BREAKDOWN',
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (var idx = 0; idx < IssuePriority.values.length; idx++) ...[
            Builder(
              builder: (context) {
                final prio = IssuePriority.values[idx];
                final count = stories.where((i) => i.priority == prio).length;
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    border: idx < IssuePriority.values.length - 1
                        ? Border(
                            bottom: BorderSide(
                              color: colors.uniformBorder.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          )
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PriorityBadge(priority: prio),
                      Text(
                        '$count stories',
                        style: context.typography.monoMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );

    final isDesktop = Responsive.isDesktop(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        lifecycleCard,
        const SizedBox(height: 14),
        _ProjectBriefCard(project: project),
        const SizedBox(height: 14),
        if (isDesktop)
          Row(
            children: [
              for (var i = 0; i < kpiCards.length; i++) ...[
                Expanded(child: kpiCards[i]),
                if (i < kpiCards.length - 1) const SizedBox(width: 14),
              ],
            ],
          )
        else ...[
          Row(
            children: [
              Expanded(child: kpiCards[0]),
              const SizedBox(width: 14),
              Expanded(child: kpiCards[1]),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: kpiCards[2]),
              const SizedBox(width: 14),
              Expanded(child: kpiCards[3]),
            ],
          ),
        ],
        const SizedBox(height: 16),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: statusCard),
              const SizedBox(width: 16),
              Expanded(child: epicsCard),
              const SizedBox(width: 16),
              Expanded(child: priorityCard),
            ],
          )
        else ...[
          statusCard,
          const SizedBox(height: 16),
          epicsCard,
          const SizedBox(height: 16),
          priorityCard,
        ],
      ],
    );
  }
}

class _ProjectBriefCard extends ConsumerStatefulWidget {
  final Project project;

  const _ProjectBriefCard({required this.project});

  @override
  ConsumerState<_ProjectBriefCard> createState() => _ProjectBriefCardState();
}

class _ProjectBriefCardState extends ConsumerState<_ProjectBriefCard> {
  bool _editing = false;
  late final TextEditingController _nameController;
  late final TextEditingController _milestoneController;
  late final TextEditingController _descController;
  late final TextEditingController _problemController;
  late final TextEditingController _scopeController;
  late final TextEditingController _techStackController;
  late final TextEditingController _audienceController;
  late final TextEditingController _archController;
  late final TextEditingController _repoController;
  late final TextEditingController _refsController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _milestoneController = TextEditingController();
    _descController = TextEditingController();
    _problemController = TextEditingController();
    _scopeController = TextEditingController();
    _techStackController = TextEditingController();
    _audienceController = TextEditingController();
    _archController = TextEditingController();
    _repoController = TextEditingController();
    _refsController = TextEditingController();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant _ProjectBriefCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.id != widget.project.id) {
      _editing = false;
      _syncControllers();
    } else if (!_editing && oldWidget.project != widget.project) {
      _syncControllers();
    }
  }

  void _syncControllers() {
    final p = widget.project;
    _nameController.text = p.name;
    _milestoneController.text = p.milestone;
    _descController.text = p.description;
    _problemController.text = p.problemStatement ?? '';
    _scopeController.text = p.scope ?? '';
    _techStackController.text = p.techStack.join(', ');
    _audienceController.text = p.targetAudience ?? '';
    _archController.text = p.architectureNotes ?? '';
    _repoController.text = p.repositoryUrl ?? '';
    _refsController.text = p.references.join(', ');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _milestoneController.dispose();
    _descController.dispose();
    _problemController.dispose();
    _scopeController.dispose();
    _techStackController.dispose();
    _audienceController.dispose();
    _archController.dispose();
    _repoController.dispose();
    _refsController.dispose();
    super.dispose();
  }

  List<String> _parseCommaList(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  void _save() {
    final p = widget.project;
    final nextName = _nameController.text.trim();
    final updated = p.copyWith(
      name: nextName.isNotEmpty ? nextName : p.name,
      milestone: _milestoneController.text.trim().isNotEmpty
          ? _milestoneController.text.trim()
          : p.milestone,
      description: _descController.text.trim(),
      problemStatement: _problemController.text.trim(),
      clearProblemStatement: _problemController.text.trim().isEmpty,
      scope: _scopeController.text.trim(),
      clearScope: _scopeController.text.trim().isEmpty,
      techStack: _parseCommaList(_techStackController.text),
      targetAudience: _audienceController.text.trim(),
      clearTargetAudience: _audienceController.text.trim().isEmpty,
      architectureNotes: _archController.text.trim(),
      clearArchitectureNotes: _archController.text.trim().isEmpty,
      repositoryUrl: _repoController.text.trim(),
      clearRepositoryUrl: _repoController.text.trim().isEmpty,
      references: _parseCommaList(_refsController.text),
    );

    final changed = ref.read(workspaceProvider.notifier).updateProject(updated);
    setState(() => _editing = false);
    if (changed) {
      ref
          .read(navigationProvider.notifier)
          .showToast('Updated ${updated.name}', undoable: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final p = widget.project;

    return UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROJECT BRIEF & DETAILS',
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: colors.textMuted,
                ),
              ),
              if (_editing)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        _syncControllers();
                        setState(() => _editing = false);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Save Details'),
                    ),
                  ],
                )
              else
                OutlinedButton(
                  onPressed: () {
                    _syncControllers();
                    setState(() => _editing = true);
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 30),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(
                    p.hasExtendedDetails ? 'Edit Details' : '+ Add Details',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_editing) ...[
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _BriefEditField(
                    label: 'PROJECT NAME',
                    controller: _nameController,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BriefEditField(
                    label: 'MILESTONE',
                    controller: _milestoneController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _BriefEditField(
              label: 'DESCRIPTION',
              controller: _descController,
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            _BriefEditField(
              label: 'PROBLEM STATEMENT (OPTIONAL)',
              controller: _problemController,
              maxLines: 3,
              hint: 'What problem does this project solve and why now?',
            ),
            const SizedBox(height: 10),
            _BriefEditField(
              label: 'SCOPE & DELIVERABLES (OPTIONAL)',
              controller: _scopeController,
              maxLines: 3,
              hint:
                  'In-scope features, non-goals, and acceptance boundaries...',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _BriefEditField(
                    label: 'TECH STACK (COMMA-SEPARATED)',
                    controller: _techStackController,
                    hint: 'e.g., Flutter, Dart, PostgreSQL',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BriefEditField(
                    label: 'TARGET AUDIENCE (OPTIONAL)',
                    controller: _audienceController,
                    hint: 'e.g., Solo developers, ops teams',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _BriefEditField(
              label: 'ARCHITECTURE & TECHNICAL NOTES (OPTIONAL)',
              controller: _archController,
              maxLines: 3,
              hint: 'System design, storage strategy, key constraints...',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _BriefEditField(
                    label: 'REPOSITORY / DOCS URL (OPTIONAL)',
                    controller: _repoController,
                    hint: 'https://github.com/org/repo',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BriefEditField(
                    label: 'REFERENCES (COMMA-SEPARATED)',
                    controller: _refsController,
                    hint: 'docs/rfc-01.md, Figma spec',
                  ),
                ),
              ],
            ),
          ] else ...[
            if (p.description.isNotEmpty) ...[
              _BriefSectionTitle('OVERVIEW'),
              const SizedBox(height: 4),
              Text(
                p.description,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
            if (p.problemStatement != null) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('PROBLEM STATEMENT'),
              const SizedBox(height: 4),
              Text(
                p.problemStatement!,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
            if (p.scope != null) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('SCOPE & DELIVERABLES'),
              const SizedBox(height: 4),
              Text(
                p.scope!,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
            if (p.techStack.isNotEmpty) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('TECH STACK'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: p.techStack
                    .map(
                      (tech) => Container(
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
                        child: Text(
                          tech,
                          style: context.typography.monoSmall.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (p.targetAudience != null) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('TARGET AUDIENCE'),
              const SizedBox(height: 4),
              Text(
                p.targetAudience!,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
            if (p.architectureNotes != null) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('ARCHITECTURE NOTES'),
              const SizedBox(height: 4),
              Text(
                p.architectureNotes!,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
            if (p.repositoryUrl != null) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('REPOSITORY / PRIMARY LINK'),
              const SizedBox(height: 4),
              Text(
                p.repositoryUrl!,
                style: context.typography.monoSmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (p.references.isNotEmpty) ...[
              const SizedBox(height: 12),
              _BriefSectionTitle('REFERENCES'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: p.references
                    .map(
                      (refItem) => Container(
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
                        child: Text(
                          refItem,
                          style: context.typography.monoMicro.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (!p.hasExtendedDetails) ...[
              const SizedBox(height: 10),
              Text(
                'Optional attributes (problem statement, scope, tech stack, architecture notes) are not set for this project.',
                style: TextStyle(
                  fontSize: AppSizes.fontXXSmall,
                  color: colors.textMuted,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BriefSectionTitle extends StatelessWidget {
  final String text;
  const _BriefSectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: AppSizes.fontMicro,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: context.thittamColors.textMuted,
      ),
    );
  }
}

class _BriefEditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;
  final String? hint;

  const _BriefEditField({
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.hint,
  });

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
            letterSpacing: 0.6,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: AppSizes.fontXSmall,
            color: colors.textPrimary,
          ),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _TimestampStat extends StatelessWidget {
  final String label;
  final String value;

  const _TimestampStat({required this.label, required this.value});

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
            letterSpacing: 0.6,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.typography.monoSmall.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SummaryKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String trailing;
  final bool trailingMuted;

  const _SummaryKpiCard({
    required this.label,
    required this.value,
    required this.trailing,
    this.trailingMuted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontXXSmall,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: context.typography.monoLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              Text(
                trailing,
                style: trailingMuted
                    ? TextStyle(
                        fontSize: AppSizes.fontXXSmall,
                        color: colors.textMuted,
                      )
                    : context.typography.monoMedium.copyWith(
                        color: colors.textSecondary,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
