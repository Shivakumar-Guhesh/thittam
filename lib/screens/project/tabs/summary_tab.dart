import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/enums.dart';
import '../../../models/project.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/responsive.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/tier_badge.dart';
import '../../../shared/widgets/uniform_card.dart';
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
    final stories = pItems.where((i) => i.isStory).toList();
    final totalStories = stories.length;
    final doneStories = stories
        .where((i) => i.status == IssueStatus.done)
        .toList();
    final inProgStories = stories
        .where((i) => i.status == IssueStatus.inProgress)
        .toList();
    final blockedStories = stories
        .where(
          (i) => i.status != IssueStatus.done && workspace.isItemBlocked(i),
        )
        .toList();
    final totalPts = stories.fold<int>(0, (sum, i) => sum + i.points);
    final donePts = doneStories.fold<int>(0, (sum, i) => sum + i.points);

    final kpiCards = [
      _SummaryKpiCard(
        label: 'Completed Stories',
        value: '${doneStories.length}',
        trailing: 'of $totalStories',
      ),
      _SummaryKpiCard(
        label: 'Stories In Progress',
        value: '${inProgStories.length}',
        trailing: 'Active work',
        trailingMuted: true,
      ),
      _SummaryKpiCard(
        label: 'Story Points Done',
        value: '$donePts',
        trailing: 'of $totalPts pts',
      ),
      _SummaryKpiCard(
        label: 'Blocked Stories',
        value: '${blockedStories.length}',
        trailing: 'Unresolved deps',
        trailingMuted: true,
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

    final typesCard = UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HIERARCHY BREAKDOWN',
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          for (var idx = 0; idx < IssueType.values.length; idx++) ...[
            Builder(
              builder: (context) {
                final t = IssueType.values[idx];
                final count = pItems.where((i) => i.type == t).length;
                final totalAll = pItems.length;
                final pct = totalAll == 0
                    ? 0
                    : ((count / totalAll) * 100).round();
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: idx < IssueType.values.length - 1
                        ? Border(
                            bottom: BorderSide(color: colors.uniformBorder),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      TierBadge(type: t),
                      const Spacer(),
                      if (!Responsive.isMobile(context))
                        Container(
                          width: 96,
                          height: AppSizes.progressBarHeight,
                          margin: const EdgeInsets.only(right: 12),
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
                            child: Container(
                              color: IssueTypeIcon.accentColorFor(t),
                            ),
                          ),
                        ),
                      SizedBox(
                        width: 28,
                        child: Text(
                          '$count',
                          textAlign: TextAlign.right,
                          style: context.typography.monoMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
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
              Expanded(child: typesCard),
              const SizedBox(width: 16),
              Expanded(child: priorityCard),
            ],
          )
        else ...[
          statusCard,
          const SizedBox(height: 16),
          typesCard,
          const SizedBox(height: 16),
          priorityCard,
        ],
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
