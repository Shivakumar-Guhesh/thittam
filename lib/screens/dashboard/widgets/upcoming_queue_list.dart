import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/enums.dart';
import '../../../models/work_item.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/responsive.dart';
import '../../../shared/utils/hierarchy_utils.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/priority_badge.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';

class UpcomingQueueList extends ConsumerWidget {
  final List<WorkItem> filteredItems;

  const UpcomingQueueList({super.key, required this.filteredItems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final workspace = ref.watch(workspaceProvider);
    final isMobile = Responsive.isMobile(context);

    final focusItems =
        filteredItems
            .where((i) => i.isStory && i.status != IssueStatus.done)
            .toList()
          ..sort(
            (a, b) => (a.dueDate ?? '9999').compareTo(b.dueDate ?? '9999'),
          );
    final visibleItems = focusItems.take(7).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'UPCOMING STORY EXECUTION QUEUE',
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: colors.textMuted,
              ),
            ),
            Text(
              'Sorted by nearest due date',
              style: TextStyle(
                fontSize: AppSizes.fontXXSmall,
                color: colors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        UniformCard(
          child: visibleItems.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No matching open stories found.',
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var idx = 0; idx < visibleItems.length; idx++) ...[
                      _QueueRow(
                        item: visibleItems[idx],
                        isBlocked: workspace.isItemBlocked(visibleItems[idx]),
                        parentLabel: HierarchyUtils.getParentChainLabel(
                          visibleItems[idx],
                          workspace.items,
                        ),
                        projectName:
                            workspace
                                .projectById(visibleItems[idx].projectId)
                                ?.name ??
                            '',
                        projectColor:
                            workspace
                                .projectById(visibleItems[idx].projectId)
                                ?.color ??
                            colors.textMuted,
                        isMobile: isMobile,
                        showBottomBorder: idx < visibleItems.length - 1,
                        onTap: () => ref
                            .read(navigationProvider.notifier)
                            .openIssueDrawer(visibleItems[idx].id),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  final WorkItem item;
  final bool isBlocked;
  final String? parentLabel;
  final String projectName;
  final Color projectColor;
  final bool isMobile;
  final bool showBottomBorder;
  final VoidCallback onTap;

  const _QueueRow({
    required this.item,
    required this.isBlocked,
    required this.parentLabel,
    required this.projectName,
    required this.projectColor,
    required this.isMobile,
    required this.showBottomBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: showBottomBorder
              ? Border(bottom: BorderSide(color: colors.uniformBorder))
              : null,
        ),
        child: Row(
          children: [
            IssueTypeIcon(type: item.type, size: 16),
            const SizedBox(width: 10),
            Text(
              item.id,
              style: context.typography.monoMedium.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      fontWeight: FontWeight.w500,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (parentLabel != null)
                    Text(
                      '↳ $parentLabel',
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
            const SizedBox(width: 12),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (isBlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusXSmall,
                      ),
                    ),
                    child: Text(
                      'BLOCKED',
                      style: context.typography.monoMicro.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (item.acceptanceCriteria.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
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
                      'AC ${item.completedCriteriaCount}/${item.acceptanceCriteria.length}',
                      style: context.typography.monoMicro.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
                    border: Border.all(color: colors.uniformBorder),
                  ),
                  child: Text(
                    '${item.points} pts',
                    style: context.typography.monoMicro.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!isMobile && projectName.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: projectColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Text(
                          projectName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppSizes.fontXXSmall,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                PriorityBadge(priority: item.priority),
                StatusPill(status: item.status),
                SizedBox(
                  width: 78,
                  child: Text(
                    item.dueDate ?? '—',
                    textAlign: TextAlign.right,
                    style: context.typography.monoSmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
