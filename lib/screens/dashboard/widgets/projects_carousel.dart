import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants/app_routes.dart';
import '../../../models/enums.dart';
import '../../../models/project.dart';
import '../../../models/work_item.dart';
import '../../../providers/navigation_provider.dart';
import '../../../shared/responsive.dart';
import '../../../shared/utils/calendar_utils.dart';
import '../../../shared/widgets/issue_type_icon.dart';
import '../../../shared/widgets/uniform_card.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_sizes.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_typography.dart';
import '../../shell/quick_create_modal.dart';

class ProjectsCarousel extends ConsumerStatefulWidget {
  final List<Project> projects;
  final List<WorkItem> allItems;

  const ProjectsCarousel({
    super.key,
    required this.projects,
    required this.allItems,
  });

  @override
  ConsumerState<ProjectsCarousel> createState() => _ProjectsCarouselState();
}

class _ProjectsCarouselState extends ConsumerState<ProjectsCarousel> {
  final ScrollController _scrollController = ScrollController();
  int _carouselIndex = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToIndex(int index, double cardWidth, int maxIndex) {
    final clamped = index.clamp(0, maxIndex);
    setState(() => _carouselIndex = clamped);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        clamped * (cardWidth + 16),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final visibleCount = Responsive.carouselVisibleCount(
          MediaQuery.sizeOf(context).width,
        );
        final total = widget.projects.length;
        final maxIndex = total <= visibleCount ? 0 : total - visibleCount;
        final safeIndex = _carouselIndex.clamp(0, maxIndex);
        final startNum = total == 0 ? 0 : safeIndex + 1;
        final endNum = (safeIndex + visibleCount).clamp(0, total);
        final cardWidth =
            (constraints.maxWidth - (16 * (visibleCount - 1))) / visibleCount;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 8,
              spacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'PROJECTS PORTFOLIO',
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusSmall,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Text(
                        'Showing $startNum–$endNum of $total',
                        style: context.typography.monoSmall,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!Responsive.isMobile(context) && total > 0) ...[
                      for (var i = 0; i <= maxIndex; i++) ...[
                        GestureDetector(
                          onTap: () => _scrollToIndex(i, cardWidth, maxIndex),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: i == safeIndex ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == safeIndex
                                  ? (isDark
                                        ? AppColors.primary
                                        : colors.textPrimary)
                                  : colors.textMuted.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMax,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      const SizedBox(width: 6),
                    ],
                    _CarouselArrowButton(
                      label: '←',
                      enabled: safeIndex > 0,
                      onTap: () =>
                          _scrollToIndex(safeIndex - 1, cardWidth, maxIndex),
                    ),
                    const SizedBox(width: 6),
                    _CarouselArrowButton(
                      label: '→',
                      enabled: safeIndex < maxIndex,
                      onTap: () =>
                          _scrollToIndex(safeIndex + 1, cardWidth, maxIndex),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => QuickCreateModal.show(
                        context,
                        startOnProjectTab: true,
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('+ New Project'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.projects.isEmpty)
              UniformCard(
                padding: const EdgeInsets.all(28),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'No projects in this workspace yet.',
                        style: TextStyle(
                          fontSize: AppSizes.fontSmall,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create a project to start tracking epics and stories locally.',
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => QuickCreateModal.show(
                          context,
                          startOnProjectTab: true,
                        ),
                        child: const Text('+ Create First Project'),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 244,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollEndNotification &&
                        cardWidth > 0) {
                      final idx = (_scrollController.offset / (cardWidth + 16))
                          .round()
                          .clamp(0, maxIndex);
                      if (idx != _carouselIndex) {
                        setState(() => _carouselIndex = idx);
                      }
                    }
                    return false;
                  },
                  child: ListView.separated(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.projects.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final proj = widget.projects[index];
                      final projItems = widget.allItems
                          .where((i) => i.projectId == proj.id)
                          .toList();
                      return SizedBox(
                        width: cardWidth,
                        child: _ProjectPortfolioCard(
                          project: proj,
                          items: projItems,
                          onTap: () {
                            ref
                                .read(navigationProvider.notifier)
                                .navigate(
                                  WorkspaceRoute.project,
                                  projectId: proj.id,
                                  subTab: ProjectTab.board,
                                );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _CarouselArrowButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            border: Border.all(color: colors.uniformBorder),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectPortfolioCard extends StatelessWidget {
  final Project project;
  final List<WorkItem> items;
  final VoidCallback onTap;

  const _ProjectPortfolioCard({
    required this.project,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final epics = items.where((i) => i.isEpic).length;
    final stories = items.where((i) => i.isStory).toList();
    final doneStories = stories
        .where((i) => i.status == IssueStatus.done)
        .length;
    final totalPts = stories.fold<int>(0, (sum, i) => sum + i.points);
    final pct = stories.isEmpty
        ? 0
        : ((doneStories / stories.length) * 100).round();

    return UniformCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: project.color),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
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
                                        border: Border.all(
                                          color: colors.uniformBorder,
                                        ),
                                      ),
                                      child: Text(
                                        project.milestone,
                                        style: context.typography.monoMicro,
                                      ),
                                    ),
                                    if (project.createdAt != null)
                                      Text(
                                        'Created ${CalendarUtils.formatDisplayDate(project.createdAt)}',
                                        style: TextStyle(
                                          fontSize: AppSizes.fontXXSmall,
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    if (project.isClosed)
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
                                          border: Border.all(
                                            color: colors.uniformBorder,
                                          ),
                                        ),
                                        child: Text(
                                          'CLOSED · ${CalendarUtils.formatDisplayDate(project.closedAt)}',
                                          style: context.typography.monoMicro
                                              .copyWith(
                                                color: colors.textSecondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  project.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: AppSizes.fontMedium,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$pct%',
                                style: context.typography.monoMedium.copyWith(
                                  fontSize: AppSizes.fontSmall,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '$doneStories/${stories.length} stories',
                                style: TextStyle(
                                  fontSize: AppSizes.fontMicro,
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        project.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          color: colors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Container(
                        height: 8,
                        width: double.infinity,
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
                          widthFactor: (pct / 100).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primary
                                  : AppColors.statusTodo,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMax,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _MetricChip(
                            leading: const IssueTypeIcon(
                              type: IssueType.epic,
                              size: 12,
                            ),
                            label: '$epics Epics',
                          ),
                          const SizedBox(width: 6),
                          _MetricChip(
                            leading: const IssueTypeIcon(
                              type: IssueType.story,
                              size: 12,
                            ),
                            label: '${stories.length} Stories',
                          ),
                          const SizedBox(width: 6),
                          _MetricChip(label: '$totalPts pts'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final Widget? leading;
  final String label;

  const _MetricChip({this.leading, required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: colors.elevated,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(color: colors.uniformBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 4)],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: context.typography.monoMicro.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
