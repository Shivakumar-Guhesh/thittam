import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_routes.dart';
import '../../constants/workspace_constants.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/responsive.dart';
import '../../shared/widgets/keyboard_shortcut_wrapper.dart';
import '../../shared/widgets/toast_banner.dart';
import '../../theme/app_animations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../calendar/global_calendar_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../importer/importer_screen.dart';
import '../project/project_workspace_screen.dart';
import '../settings/settings_screen.dart';
import 'issue_detail_drawer.dart';
import 'quick_create_modal.dart';
import 'side_bar.dart';
import 'top_context_bar.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    _searchFocusNode.dispose();
    super.dispose();
  }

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

  void _handleUndo() {
    final undoneLabel = ref.read(workspaceProvider.notifier).undo();
    final navNotifier = ref.read(navigationProvider.notifier);
    if (undoneLabel != null) {
      navNotifier.showToast('Undid: $undoneLabel');
    } else {
      navNotifier.clearToast();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final nav = ref.watch(navigationProvider);
    final themeMode = ref.watch(themeProvider);
    final workspace = ref.watch(workspaceProvider);
    final hasFixedSidebar = Responsive.hasFixedSidebar(context);

    ref.listen<int>(navigationProvider.select((s) => s.toastCounter), (_, _) {
      _toastTimer?.cancel();
      final canUndoToast = ref.read(navigationProvider).toastCanUndo;
      final duration = canUndoToast
          ? const Duration(seconds: 5)
          : AppAnimations.durationToast;
      _toastTimer = Timer(duration, () {
        if (mounted) {
          ref.read(navigationProvider.notifier).clearToast();
        }
      });
    });

    final Widget activeScreen = switch (nav.currentView) {
      WorkspaceRoute.dashboard => const DashboardScreen(),
      WorkspaceRoute.calendar => const GlobalCalendarScreen(),
      WorkspaceRoute.project => const ProjectWorkspaceScreen(),
      WorkspaceRoute.importer => const ImporterScreen(),
      WorkspaceRoute.settings => const SettingsScreen(),
    };

    return KeyboardShortcutWrapper(
      onFocusSearch: () => _searchFocusNode.requestFocus(),
      onEscape: () {
        if (nav.selectedIssueId != null) {
          ref.read(navigationProvider.notifier).closeIssueDrawer();
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: colors.canvas,
        appBar: hasFixedSidebar
            ? null
            : AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                title: Row(
                  children: [
                    const ThittamLogoBadge(size: 24),
                    const SizedBox(width: 8),
                    Text(
                      WorkspaceConstants.appName,
                      style: TextStyle(
                        fontSize: AppSizes.fontMedium,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: workspace.canUndo
                        ? 'Undo: ${workspace.nextUndoLabel}'
                        : 'Nothing to undo',
                    onPressed: workspace.canUndo ? _handleUndo : null,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: _themeTooltipFor(themeMode),
                    onPressed: () =>
                        ref.read(themeProvider.notifier).toggleTheme(),
                    icon: Icon(_themeIconFor(themeMode)),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ElevatedButton(
                      onPressed: () => QuickCreateModal.show(context),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('+ Quick Create'),
                    ),
                  ),
                ],
              ),
        drawer: hasFixedSidebar
            ? null
            : Drawer(
                width: AppSizes.sideBarWidth,
                backgroundColor: colors.surface,
                child: SafeArea(
                  child: SideBar(
                    onDestinationSelected: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
        body: SafeArea(
          top: hasFixedSidebar,
          child: Stack(
            children: [
              Row(
                children: [
                  if (hasFixedSidebar) const SideBar(),
                  Expanded(
                    child: Column(
                      children: [
                        TopContextBar(searchFocusNode: _searchFocusNode),
                        Expanded(child: activeScreen),
                      ],
                    ),
                  ),
                ],
              ),

              // Slide-over Issue Detail Drawer Backdrop
              if (nav.selectedIssueId != null)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => ref
                        .read(navigationProvider.notifier)
                        .closeIssueDrawer(),
                    child: Container(color: AppColors.modalBackdrop),
                  ),
                ),

              // Slide-over Issue Detail Drawer
              AnimatedPositioned(
                duration: AppAnimations.durationMedium,
                curve: AppAnimations.curveDrawer,
                top: 0,
                bottom: 0,
                right: nav.selectedIssueId != null
                    ? 0
                    : -AppSizes.detailDrawerMaxWidth - 20,
                width:
                    MediaQuery.sizeOf(context).width <
                        AppSizes.detailDrawerMaxWidth
                    ? MediaQuery.sizeOf(context).width
                    : AppSizes.detailDrawerMaxWidth,
                child: nav.selectedIssueId != null
                    ? IssueDetailDrawer(issueId: nav.selectedIssueId!)
                    : const SizedBox.shrink(),
              ),

              // Interactive Toast Notification with Undo
              if (nav.toastMessage != null)
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: ToastBanner(
                    message: nav.toastMessage,
                    onUndo: (nav.toastCanUndo && workspace.canUndo)
                        ? _handleUndo
                        : null,
                    onDismiss: () =>
                        ref.read(navigationProvider.notifier).clearToast(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
