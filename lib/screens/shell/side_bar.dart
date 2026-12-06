import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_routes.dart';
import '../../constants/workspace_constants.dart';
import '../../models/enums.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import 'quick_create_modal.dart';

class SideBar extends ConsumerWidget {
  final VoidCallback? onDestinationSelected;

  const SideBar({super.key, this.onDestinationSelected});

  IconData _themeIconFor(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto_outlined,
    ThemeMode.light => Icons.wb_sunny_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
  };

  String _themeTooltipFor(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Theme: Follow System (tap for Light)',
    ThemeMode.light => 'Theme: Light (tap for Dark)',
    ThemeMode.dark => 'Theme: Dark (tap for System)',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final nav = ref.watch(navigationProvider);
    final workspace = ref.watch(workspaceProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = ref.watch(isDarkModeProvider);

    final String themeStatusLabel = switch (themeMode) {
      ThemeMode.system => 'System (${isDark ? 'Dark' : 'Light'})',
      ThemeMode.light => 'Light Mode Active',
      ThemeMode.dark => 'Dark Mode Active',
    };

    void selectRoute(
      WorkspaceRoute route, {
      String? projectId,
      ProjectTab? subTab,
    }) {
      ref
          .read(navigationProvider.notifier)
          .navigate(route, projectId: projectId, subTab: subTab);
      onDestinationSelected?.call();
    }

    return Container(
      width: AppSizes.sideBarWidth,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          right: BorderSide(
            color: colors.uniformBorder,
            width: AppSizes.borderSmall,
          ),
        ),
      ),
      child: Column(
        children: [
          // Brand Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceMedium,
              vertical: AppSizes.spaceMedium,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.uniformBorder)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => selectRoute(WorkspaceRoute.dashboard),
                  child: Row(
                    children: [
                      const ThittamLogoBadge(size: 28),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            WorkspaceConstants.appName,
                            style: TextStyle(
                              fontSize: AppSizes.fontMedium,
                              fontWeight: FontWeight.w700,
                              height: 1.0,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            WorkspaceConstants.appSubtitle,
                            style: TextStyle(
                              fontSize: AppSizes.fontXXSmall,
                              fontWeight: FontWeight.w500,
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Tooltip(
                  message: _themeTooltipFor(themeMode),
                  child: InkWell(
                    onTap: () => ref.read(themeProvider.notifier).toggleTheme(),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusMedium,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Icon(
                        _themeIconFor(themeMode),
                        size: 16,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Quick Action Button
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  onDestinationSelected?.call();
                  QuickCreateModal.show(context);
                },
                icon: const Icon(Icons.add, size: 15),
                label: const Text('Quick Story / Project'),
              ),
            ),
          ),

          // Primary Workspace Navigation
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                  child: Text(
                    'WORKSPACE',
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                      color: colors.textMuted,
                    ),
                  ),
                ),
                _NavTile(
                  icon: Icons.grid_view_rounded,
                  label: 'Global Dashboard',
                  active: nav.currentView == WorkspaceRoute.dashboard,
                  onTap: () => selectRoute(WorkspaceRoute.dashboard),
                ),
                const SizedBox(height: 2),
                _NavTile(
                  icon: Icons.calendar_today_outlined,
                  label: 'Global Calendar',
                  active: nav.currentView == WorkspaceRoute.calendar,
                  onTap: () => selectRoute(WorkspaceRoute.calendar),
                ),
                const SizedBox(height: 2),
                _NavTile(
                  icon: Icons.auto_awesome_outlined,
                  label: 'LLM Payload Importer',
                  active: nav.currentView == WorkspaceRoute.importer,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusXSmall,
                      ),
                    ),
                    child: Text(
                      'AI',
                      style: context.typography.monoMicro.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onTap: () => selectRoute(WorkspaceRoute.importer),
                ),
                const SizedBox(height: 2),
                _NavTile(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  active: nav.currentView == WorkspaceRoute.settings,
                  onTap: () => selectRoute(WorkspaceRoute.settings),
                ),
              ],
            ),
          ),

          // Projects List
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 4, 6),
                    child: Row(
                      children: [
                        Text(
                          'PROJECTS',
                          style: TextStyle(
                            fontSize: AppSizes.fontMicro,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                            color: colors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            onDestinationSelected?.call();
                            QuickCreateModal.show(
                              context,
                              startOnProjectTab: true,
                            );
                          },
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusXSmall,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              '+',
                              style: TextStyle(
                                fontSize: AppSizes.fontSmall,
                                fontWeight: FontWeight.w600,
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: workspace.projects.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            child: Text(
                              'No projects yet',
                              style: TextStyle(
                                fontSize: AppSizes.fontXXSmall,
                                color: colors.textMuted,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: workspace.projects.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 3),
                            itemBuilder: (context, index) {
                              final proj = workspace.projects[index];
                              final isSelected =
                                  nav.currentView == WorkspaceRoute.project &&
                                  nav.activeProjectId == proj.id;
                              final openCount = workspace.items
                                  .where(
                                    (i) =>
                                        i.projectId == proj.id &&
                                        i.isStory &&
                                        i.status != IssueStatus.done,
                                  )
                                  .length;
                              final initial = proj.name.trim().isNotEmpty
                                  ? proj.name.trim()[0].toUpperCase()
                                  : 'P';

                              return InkWell(
                                onTap: () => selectRoute(
                                  WorkspaceRoute.project,
                                  projectId: proj.id,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMedium,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.elevated
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusMedium,
                                    ),
                                    border: Border.all(
                                      color: isSelected
                                          ? colors.uniformBorder
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 20,
                                        height: 20,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: proj.color,
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        child: Text(
                                          initial,
                                          style: context.typography.monoMicro
                                              .copyWith(
                                                color: proj.onColor,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          proj.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: AppSizes.fontXSmall,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: proj.isClosed
                                                ? colors.textMuted
                                                : (isSelected
                                                      ? colors.textPrimary
                                                      : colors.textSecondary),
                                            decoration: proj.isClosed
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? colors.surface
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radiusXSmall,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? colors.uniformBorder
                                                : Colors.transparent,
                                          ),
                                        ),
                                        child: Text(
                                          '$openCount',
                                          style: context.typography.monoMicro
                                              .copyWith(
                                                color: isSelected
                                                    ? colors.textPrimary
                                                    : colors.textMuted,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),

          // Theme Footer Card (Follow System / Light / Dark)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.uniformBorder)),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.elevated,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                border: Border.all(color: colors.uniformBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Theme',
                        style: TextStyle(
                          fontSize: AppSizes.fontXXSmall,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        themeStatusLabel,
                        style: TextStyle(
                          fontSize: AppSizes.fontMicro,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                      border: Border.all(color: colors.uniformBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SidebarThemeChip(
                            label: 'System',
                            selected: themeMode == ThemeMode.system,
                            onTap: () => ref
                                .read(themeProvider.notifier)
                                .setThemeMode(ThemeMode.system),
                          ),
                        ),
                        Expanded(
                          child: _SidebarThemeChip(
                            label: 'Light',
                            selected: themeMode == ThemeMode.light,
                            onTap: () => ref
                                .read(themeProvider.notifier)
                                .setThemeMode(ThemeMode.light),
                          ),
                        ),
                        Expanded(
                          child: _SidebarThemeChip(
                            label: 'Dark',
                            selected: themeMode == ThemeMode.dark,
                            onTap: () => ref
                                .read(themeProvider.notifier)
                                .setThemeMode(ThemeMode.dark),
                          ),
                        ),
                      ],
                    ),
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

class _SidebarThemeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarThemeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusXSmall),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.onPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class ThittamLogoBadge extends StatelessWidget {
  final double size;

  const ThittamLogoBadge({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(painter: _ThittamLogoPainter()),
    );
  }
}

class _ThittamLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);
    final paint = Paint()
      ..color = AppColors.onPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(const Offset(4, 6), const Offset(20, 6), paint);
    canvas.drawLine(const Offset(9, 6), const Offset(9, 19), paint);
    canvas.drawLine(const Offset(14, 11), const Offset(20, 11), paint);
    canvas.drawLine(const Offset(14, 16), const Offset(18, 16), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Widget? trailing;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.active,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? colors.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(
            color: active ? colors.uniformBorder : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? colors.textPrimary : colors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
