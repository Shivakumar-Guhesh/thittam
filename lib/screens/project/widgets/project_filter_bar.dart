import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants/app_routes.dart';
import '../../../models/enums.dart';
import '../../../providers/filter_provider.dart';
import '../../../providers/navigation_provider.dart';
import '../../../providers/workspace_provider.dart';
import '../../../shared/utils/hierarchy_utils.dart';
import '../../../shared/widgets/app_dropdown.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';

class ProjectFilterBar extends ConsumerWidget {
  final String projectId;

  const ProjectFilterBar({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final filter = ref.watch(filterProvider);
    final nav = ref.watch(navigationProvider);
    final allItems = ref.watch(workspaceProvider).items;
    final uniqueLabels = HierarchyUtils.uniqueProjectLabels(
      projectId,
      allItems,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
            spacing: 4,
            runSpacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  'TYPE:',
                  style: TextStyle(
                    fontSize: AppSizes.fontMicro,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: colors.textMuted,
                  ),
                ),
              ),
              _TypeChip(
                label: 'ALL',
                active: filter.filterType == null,
                onTap: () =>
                    ref.read(filterProvider.notifier).setFilterType(null),
              ),
              ...IssueType.values.map(
                (type) => _TypeChip(
                  label: type.label,
                  icon: IssueTypeIcon(type: type, size: 12),
                  active: filter.filterType == type,
                  onTap: () =>
                      ref.read(filterProvider.notifier).setFilterType(type),
                ),
              ),
              const SizedBox(width: 6),
              _TypeChip(
                label: 'BLOCKED',
                active: filter.onlyBlocked,
                onTap: () =>
                    ref.read(filterProvider.notifier).toggleOnlyBlocked(),
              ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              if (nav.projectTab == ProjectTab.board) ...[
                Text(
                  'SWIMLANE:',
                  style: TextStyle(
                    fontSize: AppSizes.fontMicro,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: colors.textMuted,
                  ),
                ),
                AppDropdown<BoardGroupBy>(
                  compact: true,
                  value: filter.boardGroupBy,
                  options: BoardGroupBy.values
                      .map((g) => AppDropdownOption(value: g, label: g.label))
                      .toList(),
                  onChanged: (v) =>
                      ref.read(filterProvider.notifier).setBoardGroupBy(v),
                ),
              ],
              AppDropdown<String?>(
                compact: true,
                value: uniqueLabels.contains(filter.filterLabel)
                    ? filter.filterLabel
                    : null,
                options: [
                  const AppDropdownOption<String?>(
                    value: null,
                    label: 'All Labels',
                  ),
                  ...uniqueLabels.map(
                    (l) => AppDropdownOption<String?>(value: l, label: '#$l'),
                  ),
                ],
                onChanged: (v) =>
                    ref.read(filterProvider.notifier).setFilterLabel(v),
              ),
              AppDropdown<IssuePriority?>(
                compact: true,
                value: filter.filterPriority,
                options: [
                  const AppDropdownOption<IssuePriority?>(
                    value: null,
                    label: 'All Priorities',
                  ),
                  ...IssuePriority.values.map(
                    (p) => AppDropdownOption<IssuePriority?>(
                      value: p,
                      label: p.label,
                    ),
                  ),
                ],
                onChanged: (v) =>
                    ref.read(filterProvider.notifier).setFilterPriority(v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final Widget? icon;
  final bool active;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? colors.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          border: Border.all(
            color: active ? colors.uniformBorder : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 4)],
            Text(
              label,
              style: context.typography.monoSmall.copyWith(
                color: active ? colors.textPrimary : colors.textSecondary,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
