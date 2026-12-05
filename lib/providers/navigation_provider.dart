import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_routes.dart';
import '../models/enums.dart';
import 'filter_provider.dart';
import 'workspace_provider.dart';

class NavigationState {
  final WorkspaceRoute currentView;
  final String activeProjectId;
  final ProjectTab projectTab;
  final String? selectedIssueId;
  final String? toastMessage;
  final int toastCounter;

  const NavigationState({
    this.currentView = WorkspaceRoute.dashboard,
    this.activeProjectId = 'proj-thittam',
    this.projectTab = ProjectTab.summary,
    this.selectedIssueId,
    this.toastMessage,
    this.toastCounter = 0,
  });

  NavigationState copyWith({
    WorkspaceRoute? currentView,
    String? activeProjectId,
    ProjectTab? projectTab,
    String? selectedIssueId,
    bool clearSelectedIssue = false,
    String? toastMessage,
    bool clearToast = false,
    int? toastCounter,
  }) {
    return NavigationState(
      currentView: currentView ?? this.currentView,
      activeProjectId: activeProjectId ?? this.activeProjectId,
      projectTab: projectTab ?? this.projectTab,
      selectedIssueId: clearSelectedIssue
          ? null
          : (selectedIssueId ?? this.selectedIssueId),
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
      toastCounter: toastCounter ?? this.toastCounter,
    );
  }
}

class NavigationNotifier extends Notifier<NavigationState> {
  @override
  NavigationState build() {
    final projects = ref.read(workspaceProvider).projects;
    return NavigationState(
      activeProjectId: projects.isNotEmpty ? projects.first.id : '',
    );
  }

  void navigate(WorkspaceRoute view, {String? projectId, ProjectTab? subTab}) {
    var nextProjectId = state.activeProjectId;
    var nextTab = state.projectTab;

    if (projectId != null) {
      if (state.activeProjectId != projectId) {
        ref.read(filterProvider.notifier).clearBacklogEpicFilter();
      }
      nextProjectId = projectId;
      final proj = ref.read(workspaceProvider).projectById(projectId);
      if (subTab != null) {
        nextTab = subTab;
      } else if (view == WorkspaceRoute.project &&
          nextTab == ProjectTab.backlog &&
          proj?.mode == ProjectMode.kanban) {
        nextTab = ProjectTab.board;
      }
    }

    state = state.copyWith(
      currentView: view,
      activeProjectId: nextProjectId,
      projectTab: nextTab,
    );
  }

  void selectProjectTab(ProjectTab tab) {
    state = state.copyWith(projectTab: tab);
  }

  void openIssueDrawer(String issueId) {
    state = state.copyWith(selectedIssueId: issueId);
  }

  void closeIssueDrawer() {
    state = state.copyWith(clearSelectedIssue: true);
  }

  void showToast(String message) {
    state = state.copyWith(
      toastMessage: message,
      toastCounter: state.toastCounter + 1,
    );
  }

  void clearToast() {
    state = state.copyWith(clearToast: true);
  }
}

final navigationProvider =
    NotifierProvider<NavigationNotifier, NavigationState>(
      NavigationNotifier.new,
    );

class SidebarExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggleSideBar() => state = !state;
  void setExpanded(bool value) => state = value;
}

final isSidebarExpandedProvider =
    NotifierProvider<SidebarExpandedNotifier, bool>(
      SidebarExpandedNotifier.new,
    );
