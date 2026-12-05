import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/workspace_constants.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/sprint.dart';
import '../models/work_item.dart';
import '../repositories/project_repository.dart';
import 'repository_provider.dart';
import 'settings_provider.dart';

final initialBundlesProvider = Provider<List<ProjectBundle>>((ref) {
  return const [];
});

class WorkspaceState {
  final List<Project> projects;
  final List<Sprint> sprints;
  final List<WorkItem> items;

  const WorkspaceState({
    this.projects = const [],
    this.sprints = const [],
    this.items = const [],
  });

  Project? projectById(String id) {
    for (final p in projects) {
      if (p.id == id) return p;
    }
    return projects.isNotEmpty ? projects.first : null;
  }

  WorkItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<Sprint> sprintsForProject(
    String projectId, {
    bool includeClosed = false,
  }) {
    return sprints
        .where(
          (s) =>
              s.projectId == projectId &&
              (includeClosed || s.state != SprintState.closed),
        )
        .toList();
  }

  List<WorkItem> itemsForProject(String projectId) {
    return items.where((i) => i.projectId == projectId).toList();
  }

  String generateNextId(String projectId, {String fallbackPrefix = 'THM'}) {
    final proj = projectById(projectId);
    final prefix = proj?.key ?? fallbackPrefix;
    final prefixDash = '$prefix-';
    final nums = items
        .where((i) => i.id.startsWith(prefixDash))
        .map((i) => int.tryParse(i.id.split('-').last))
        .whereType<int>()
        .toList();

    final next = nums.isEmpty
        ? WorkspaceConstants.defaultStartingIssueNumber
        : nums.reduce((a, b) => a > b ? a : b) + 1;
    return '$prefix-$next';
  }
}

class WorkspaceNotifier extends Notifier<WorkspaceState> {
  @override
  WorkspaceState build() {
    final bundles = ref.watch(initialBundlesProvider);
    return _fromBundles(bundles);
  }

  WorkspaceState _fromBundles(List<ProjectBundle> bundles) {
    return WorkspaceState(
      projects: bundles.map((b) => b.project).toList(),
      sprints: bundles.expand((b) => b.sprints).toList(),
      items: bundles.expand((b) => b.items).toList(),
    );
  }

  Future<void> _persistProject(String projectId) async {
    final proj = state.projectById(projectId);
    if (proj == null || proj.id != projectId) return;

    final storagePath = ref.read(settingsProvider).storagePath;
    if (storagePath.isEmpty) return;

    final bundle = ProjectBundle(
      project: proj,
      sprints: state.sprints.where((s) => s.projectId == projectId).toList(),
      items: state.items.where((i) => i.projectId == projectId).toList(),
    );
    await ref
        .read(projectRepositoryProvider)
        .saveProjectBundle(storagePath, bundle);
  }

  Future<void> reloadFromDisk(String storagePath) async {
    final bundles = await ref
        .read(projectRepositoryProvider)
        .loadWorkspaceProjects(storagePath);
    state = _fromBundles(bundles);
  }

  Future<void> resetDemoData() async {
    final storagePath = ref.read(settingsProvider).storagePath;
    final bundles = await ref
        .read(projectRepositoryProvider)
        .seedDemoWorkspace(storagePath);
    state = _fromBundles(bundles);
  }

  Project createProject({
    required String name,
    required String key,
    required ProjectMode mode,
    required String colorHex,
    required String milestone,
    required String description,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final cleanKey = key.trim().toUpperCase();
    final project = Project(
      id: 'proj-$now',
      key: cleanKey,
      name: name.trim(),
      mode: mode,
      colorHex: colorHex,
      description: description.trim().isNotEmpty
          ? description.trim()
          : 'Local single-user project workspace.',
      milestone: milestone.trim().isNotEmpty ? milestone.trim() : 'v1.0',
    );

    final nextSprints = List<Sprint>.from(state.sprints);
    if (mode == ProjectMode.scrum) {
      nextSprints.add(
        Sprint(
          id: 'spr-$now',
          projectId: project.id,
          name: '$cleanKey Sprint 1',
          goal: 'Initial sprint scope.',
          startDate: '2026-12-05',
          endDate: '2026-12-19',
          state: SprintState.active,
        ),
      );
    }

    state = WorkspaceState(
      projects: [...state.projects, project],
      sprints: nextSprints,
      items: state.items,
    );
    _persistProject(project.id);
    return project;
  }

  void setProjectMode(String projectId, ProjectMode mode) {
    final updatedProjects = state.projects
        .map((p) => p.id == projectId ? p.copyWith(mode: mode) : p)
        .toList();
    state = WorkspaceState(
      projects: updatedProjects,
      sprints: state.sprints,
      items: state.items,
    );
    _persistProject(projectId);
  }

  Sprint createSprint(String projectId) {
    final proj = state.projectById(projectId);
    final count =
        state.sprints.where((s) => s.projectId == projectId).length + 1;
    final sprint = Sprint(
      id: 'spr-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      name: '${proj?.key ?? 'PRJ'} Sprint ${count + 10}',
      goal: 'Focused sprint execution batch.',
      startDate: '2026-12-15',
      endDate: '2026-12-28',
      state: SprintState.future,
    );

    state = WorkspaceState(
      projects: state.projects,
      sprints: [...state.sprints, sprint],
      items: state.items,
    );
    _persistProject(projectId);
    return sprint;
  }

  Sprint? startSprint(String sprintId) {
    Sprint? target;
    for (final s in state.sprints) {
      if (s.id == sprintId) target = s;
    }
    if (target == null) return null;

    final updatedSprints = state.sprints.map((s) {
      if (s.projectId == target!.projectId && s.state == SprintState.active) {
        return s.copyWith(state: SprintState.closed);
      }
      if (s.id == sprintId) {
        return s.copyWith(state: SprintState.active);
      }
      return s;
    }).toList();

    state = WorkspaceState(
      projects: state.projects,
      sprints: updatedSprints,
      items: state.items,
    );
    _persistProject(target.projectId);
    return target;
  }

  Sprint? completeSprint(String sprintId) {
    Sprint? target;
    for (final s in state.sprints) {
      if (s.id == sprintId) target = s;
    }
    if (target == null) return null;

    final updatedSprints = state.sprints
        .map(
          (s) => s.id == sprintId ? s.copyWith(state: SprintState.closed) : s,
        )
        .toList();

    final updatedItems = state.items.map((item) {
      if (item.sprintId == sprintId && item.status != IssueStatus.done) {
        return item.copyWith(
          clearSprintId: true,
          status: item.status == IssueStatus.inProgress
              ? IssueStatus.todo
              : item.status,
        );
      }
      return item;
    }).toList();

    state = WorkspaceState(
      projects: state.projects,
      sprints: updatedSprints,
      items: updatedItems,
    );
    _persistProject(target.projectId);
    return target;
  }

  WorkItem createWorkItem({
    required String projectId,
    String? sprintId,
    required IssueType type,
    String? parentId,
    required String title,
    String description = '',
    IssueStatus status = IssueStatus.todo,
    IssuePriority priority = IssuePriority.medium,
    int points = 3,
    String? dueDate,
    List<String> labels = const [],
  }) {
    final prefix = ref.read(settingsProvider).defaultPrefix;
    final id = state.generateNextId(projectId, fallbackPrefix: prefix);
    final item = WorkItem(
      id: id,
      projectId: projectId,
      sprintId: (sprintId != null && sprintId.isNotEmpty) ? sprintId : null,
      type: type,
      parentId: (parentId != null && parentId.isNotEmpty) ? parentId : null,
      title: title.trim(),
      description: description.trim(),
      status: status,
      priority: priority,
      points: points,
      dueDate: (dueDate != null && dueDate.trim().isNotEmpty)
          ? dueDate.trim()
          : null,
      labels: labels,
    );

    state = WorkspaceState(
      projects: state.projects,
      sprints: state.sprints,
      items: [...state.items, item],
    );
    _persistProject(projectId);
    return item;
  }

  void updateWorkItem(WorkItem updated) {
    final nextItems = state.items
        .map((i) => i.id == updated.id ? updated : i)
        .toList();
    state = WorkspaceState(
      projects: state.projects,
      sprints: state.sprints,
      items: nextItems,
    );
    _persistProject(updated.projectId);
  }

  void moveItemStatus(String itemId, int delta) {
    final item = state.itemById(itemId);
    if (item == null) return;
    final idx = IssueStatus.values.indexOf(item.status);
    final nextIdx = idx + delta;
    if (nextIdx >= 0 && nextIdx < IssueStatus.values.length) {
      updateWorkItem(item.copyWith(status: IssueStatus.values[nextIdx]));
    }
  }

  void deleteWorkItem(String itemId) {
    final target = state.itemById(itemId);
    if (target == null) return;

    final nextItems = state.items
        .where((i) => i.id != itemId)
        .map((i) => i.parentId == itemId ? i.copyWith(clearParentId: true) : i)
        .toList();

    state = WorkspaceState(
      projects: state.projects,
      sprints: state.sprints,
      items: nextItems,
    );
    _persistProject(target.projectId);
  }

  void importMappedItems(String projectId, List<WorkItem> importedItems) {
    state = WorkspaceState(
      projects: state.projects,
      sprints: state.sprints,
      items: [...state.items, ...importedItems],
    );
    _persistProject(projectId);
  }
}

final workspaceProvider = NotifierProvider<WorkspaceNotifier, WorkspaceState>(
  WorkspaceNotifier.new,
);
