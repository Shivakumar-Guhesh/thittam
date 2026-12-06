import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_routes.dart';
import '../models/enums.dart';
import '../models/work_item.dart';
import 'navigation_provider.dart';
import 'settings_provider.dart';
import 'workspace_provider.dart';

class FilterState {
  final String searchQuery;
  final IssueType? filterType;
  final IssuePriority? filterPriority;
  final String? filterLabel;
  final String? backlogEpicFilter;
  final bool epicsPanelOpen;
  final BoardGroupBy boardGroupBy;
  final String? globalCalendarProjectFilter;
  final int calendarYear;
  final int calendarMonth; // 1-12
  final Set<String> collapsedNodes;

  const FilterState({
    this.searchQuery = '',
    this.filterType,
    this.filterPriority,
    this.filterLabel,
    this.backlogEpicFilter,
    this.epicsPanelOpen = true,
    this.boardGroupBy = BoardGroupBy.none,
    this.globalCalendarProjectFilter,
    required this.calendarYear,
    required this.calendarMonth,
    this.collapsedNodes = const {},
  });

  FilterState copyWith({
    String? searchQuery,
    IssueType? filterType,
    bool clearFilterType = false,
    IssuePriority? filterPriority,
    bool clearFilterPriority = false,
    String? filterLabel,
    bool clearFilterLabel = false,
    String? backlogEpicFilter,
    bool clearBacklogEpicFilter = false,
    bool? epicsPanelOpen,
    BoardGroupBy? boardGroupBy,
    String? globalCalendarProjectFilter,
    bool clearGlobalCalendarProject = false,
    int? calendarYear,
    int? calendarMonth,
    Set<String>? collapsedNodes,
  }) {
    return FilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: clearFilterType ? null : (filterType ?? this.filterType),
      filterPriority: clearFilterPriority
          ? null
          : (filterPriority ?? this.filterPriority),
      filterLabel: clearFilterLabel ? null : (filterLabel ?? this.filterLabel),
      backlogEpicFilter: clearBacklogEpicFilter
          ? null
          : (backlogEpicFilter ?? this.backlogEpicFilter),
      epicsPanelOpen: epicsPanelOpen ?? this.epicsPanelOpen,
      boardGroupBy: boardGroupBy ?? this.boardGroupBy,
      globalCalendarProjectFilter: clearGlobalCalendarProject
          ? null
          : (globalCalendarProjectFilter ?? this.globalCalendarProjectFilter),
      calendarYear: calendarYear ?? this.calendarYear,
      calendarMonth: calendarMonth ?? this.calendarMonth,
      collapsedNodes: collapsedNodes ?? this.collapsedNodes,
    );
  }
}

class FilterNotifier extends Notifier<FilterState> {
  @override
  FilterState build() {
    final now = DateTime.now();
    return FilterState(calendarYear: now.year, calendarMonth: now.month);
  }

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query.trim().toLowerCase());

  void setFilterType(IssueType? type) =>
      state = state.copyWith(filterType: type, clearFilterType: type == null);

  void setFilterPriority(IssuePriority? priority) => state = state.copyWith(
    filterPriority: priority,
    clearFilterPriority: priority == null,
  );

  void setFilterLabel(String? label) => state = state.copyWith(
    filterLabel: label,
    clearFilterLabel: label == null,
  );

  void toggleBacklogEpicFilter(String? epicId) {
    if (epicId == null || state.backlogEpicFilter == epicId) {
      state = state.copyWith(clearBacklogEpicFilter: true);
    } else {
      state = state.copyWith(backlogEpicFilter: epicId);
    }
  }

  void clearBacklogEpicFilter() =>
      state = state.copyWith(clearBacklogEpicFilter: true);

  void setEpicsPanelOpen(bool open) =>
      state = state.copyWith(epicsPanelOpen: open);

  void setBoardGroupBy(BoardGroupBy groupBy) =>
      state = state.copyWith(boardGroupBy: groupBy);

  void toggleGlobalCalendarProject(String? projectId) {
    if (projectId == null || state.globalCalendarProjectFilter == projectId) {
      state = state.copyWith(clearGlobalCalendarProject: true);
    } else {
      state = state.copyWith(globalCalendarProjectFilter: projectId);
    }
  }

  void setGlobalCalendarProject(String? projectId) => state = state.copyWith(
    globalCalendarProjectFilter: projectId,
    clearGlobalCalendarProject: projectId == null,
  );

  void changeCalendarMonth(int delta) {
    var month = state.calendarMonth + delta;
    var year = state.calendarYear;
    if (month > 12) {
      month = 1;
      year++;
    } else if (month < 1) {
      month = 12;
      year--;
    }
    state = state.copyWith(calendarYear: year, calendarMonth: month);
  }

  void resetCalendarToday() {
    final now = DateTime.now();
    state = state.copyWith(calendarYear: now.year, calendarMonth: now.month);
  }

  void toggleTreeNode(String nodeId) {
    final next = Set<String>.from(state.collapsedNodes);
    if (!next.add(nodeId)) {
      next.remove(nodeId);
    }
    state = state.copyWith(collapsedNodes: next);
  }

  void expandAllTreeNodes() => state = state.copyWith(collapsedNodes: const {});
}

final filterProvider = NotifierProvider<FilterNotifier, FilterState>(
  FilterNotifier.new,
);

/// Filtered items for the active project workspace tabs.
final filteredProjectItemsProvider = Provider.family<List<WorkItem>, String>((
  ref,
  projectId,
) {
  final workspace = ref.watch(workspaceProvider);
  final filter = ref.watch(filterProvider);
  final settings = ref.watch(settingsProvider);
  final nav = ref.watch(navigationProvider);

  return workspace.items.where((item) {
    if (item.projectId != projectId) return false;
    if (!settings.isTierEnabled(item.type)) return false;
    if (filter.filterType != null && item.type != filter.filterType) {
      return false;
    }
    if (filter.filterPriority != null &&
        item.priority != filter.filterPriority) {
      return false;
    }
    if (filter.filterLabel != null &&
        !item.labels.contains(filter.filterLabel)) {
      return false;
    }

    if (filter.backlogEpicFilter != null &&
        nav.projectTab == ProjectTab.backlog) {
      final epicId = filter.backlogEpicFilter!;
      final matchesDirect = item.id == epicId || item.parentId == epicId;
      final parent = item.parentId != null
          ? workspace.itemById(item.parentId!)
          : null;
      final grandParent = parent?.parentId != null
          ? workspace.itemById(parent!.parentId!)
          : null;
      final matchesAncestor =
          parent?.parentId == epicId || grandParent?.parentId == epicId;
      if (!matchesDirect && !matchesAncestor) return false;
    }

    if (filter.searchQuery.isNotEmpty) {
      final q = filter.searchQuery;
      final matchesTitle = item.title.toLowerCase().contains(q);
      final matchesId = item.id.toLowerCase().contains(q);
      final matchesLabel = item.labels.any((l) => l.toLowerCase().contains(q));
      if (!matchesTitle && !matchesId && !matchesLabel) return false;
    }

    return true;
  }).toList();
});

/// Filtered items for the Global Calendar screen.
final filteredGlobalCalendarItemsProvider = Provider<List<WorkItem>>((ref) {
  final workspace = ref.watch(workspaceProvider);
  final filter = ref.watch(filterProvider);
  final settings = ref.watch(settingsProvider);

  return workspace.items.where((item) {
    if (!settings.isTierEnabled(item.type)) return false;
    if (filter.globalCalendarProjectFilter != null &&
        item.projectId != filter.globalCalendarProjectFilter) {
      return false;
    }
    if (filter.searchQuery.isNotEmpty) {
      final q = filter.searchQuery;
      if (!item.title.toLowerCase().contains(q) &&
          !item.id.toLowerCase().contains(q)) {
        return false;
      }
    }
    return true;
  }).toList();
});
