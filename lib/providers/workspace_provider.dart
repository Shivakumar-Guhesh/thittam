import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/workspace_constants.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/sprint.dart';
import '../models/work_item.dart';
import '../repositories/project_repository.dart';
import '../shared/utils/calendar_utils.dart';
import 'repository_provider.dart';
import 'settings_provider.dart';

final initialBundlesProvider = Provider<List<ProjectBundle>>((ref) {
  return const [];
});

class WorkspaceHistoryEntry {
  final String label;
  final WorkspaceState snapshot;
  final Set<String> affectedProjectIds;

  const WorkspaceHistoryEntry({
    required this.label,
    required this.snapshot,
    required this.affectedProjectIds,
  });
}

class WorkspaceState {
  final List<Project> projects;
  final List<Sprint> sprints;
  final List<WorkItem> items;
  final List<WorkspaceHistoryEntry> undoStack;
  final List<WorkspaceHistoryEntry> redoStack;

  const WorkspaceState({
    this.projects = const [],
    this.sprints = const [],
    this.items = const [],
    this.undoStack = const [],
    this.redoStack = const [],
  });

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
  String? get nextUndoLabel =>
      undoStack.isNotEmpty ? undoStack.last.label : null;
  String? get nextRedoLabel =>
      redoStack.isNotEmpty ? redoStack.last.label : null;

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

  List<WorkItem> epicsForProject(String projectId) {
    return items.where((i) => i.projectId == projectId && i.isEpic).toList();
  }

  List<WorkItem> storiesForProject(String projectId) {
    return items.where((i) => i.projectId == projectId && i.isStory).toList();
  }

  List<WorkItem> unresolvedBlockersFor(WorkItem item) {
    if (item.dependsOn.isEmpty) return const [];
    final blockers = <WorkItem>[];
    for (final depId in item.dependsOn) {
      final dep = itemById(depId);
      if (dep != null && dep.status != IssueStatus.done) {
        blockers.add(dep);
      }
    }
    return blockers;
  }

  bool isItemBlocked(WorkItem item) => unresolvedBlockersFor(item).isNotEmpty;

  List<WorkItem> dependentsOf(String itemId) {
    return items.where((i) => i.dependsOn.contains(itemId)).toList();
  }

  /// Returns true if adding [candidateDepId] to [itemId.dependsOn] creates a cycle.
  bool wouldCreateDependencyCycle(String itemId, String candidateDepId) {
    if (itemId == candidateDepId) return true;
    final visited = <String>{};
    final queue = <String>[candidateDepId];
    while (queue.isNotEmpty) {
      final currentId = queue.removeLast();
      if (currentId == itemId) return true;
      if (!visited.add(currentId)) continue;
      final current = itemById(currentId);
      if (current != null) {
        queue.addAll(current.dependsOn);
      }
    }
    return false;
  }

  String generateNextId(
    String projectId, {
    String fallbackPrefix = WorkspaceConstants.defaultProjectPrefix,
  }) {
    final prefix = fallbackPrefix.trim().isNotEmpty
        ? fallbackPrefix.trim().toUpperCase()
        : WorkspaceConstants.defaultProjectPrefix;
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
  static const int _maxHistoryDepth = 40;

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

  WorkspaceState _dataSnapshot(WorkspaceState s) => WorkspaceState(
    projects: List<Project>.unmodifiable(s.projects),
    sprints: List<Sprint>.unmodifiable(s.sprints),
    items: List<WorkItem>.unmodifiable(s.items),
  );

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

  List<Project> _touchProjectTimestamp(
    List<Project> projects,
    String projectId,
    String timestamp,
  ) {
    return projects
        .map((p) => p.id == projectId ? p.copyWith(updatedAt: timestamp) : p)
        .toList();
  }

  void _commitMutation({
    required String actionLabel,
    required WorkspaceState nextDataState,
    required Iterable<String> persistProjectIds,
  }) {
    final affected = persistProjectIds.toSet();
    final nextUndo = [
      ...state.undoStack,
      WorkspaceHistoryEntry(
        label: actionLabel,
        snapshot: _dataSnapshot(state),
        affectedProjectIds: affected,
      ),
    ];
    if (nextUndo.length > _maxHistoryDepth) {
      nextUndo.removeRange(0, nextUndo.length - _maxHistoryDepth);
    }

    state = WorkspaceState(
      projects: nextDataState.projects,
      sprints: nextDataState.sprints,
      items: nextDataState.items,
      undoStack: nextUndo,
      redoStack: const [],
    );

    for (final pid in affected) {
      _persistProject(pid);
    }
  }

  String? undo() {
    if (state.undoStack.isEmpty) return null;
    final entry = state.undoStack.last;
    final remainingUndo = state.undoStack.sublist(
      0,
      state.undoStack.length - 1,
    );
    final nextRedo = [
      ...state.redoStack,
      WorkspaceHistoryEntry(
        label: entry.label,
        snapshot: _dataSnapshot(state),
        affectedProjectIds: entry.affectedProjectIds,
      ),
    ];

    state = WorkspaceState(
      projects: entry.snapshot.projects,
      sprints: entry.snapshot.sprints,
      items: entry.snapshot.items,
      undoStack: remainingUndo,
      redoStack: nextRedo,
    );

    for (final pid in entry.affectedProjectIds) {
      _persistProject(pid);
    }
    return entry.label;
  }

  String? redo() {
    if (state.redoStack.isEmpty) return null;
    final entry = state.redoStack.last;
    final remainingRedo = state.redoStack.sublist(
      0,
      state.redoStack.length - 1,
    );
    final nextUndo = [
      ...state.undoStack,
      WorkspaceHistoryEntry(
        label: entry.label,
        snapshot: _dataSnapshot(state),
        affectedProjectIds: entry.affectedProjectIds,
      ),
    ];

    state = WorkspaceState(
      projects: entry.snapshot.projects,
      sprints: entry.snapshot.sprints,
      items: entry.snapshot.items,
      undoStack: nextUndo,
      redoStack: remainingRedo,
    );

    for (final pid in entry.affectedProjectIds) {
      _persistProject(pid);
    }
    return entry.label;
  }

  Future<void> reloadFromDisk(String storagePath) async {
    final bundles = await ref
        .read(projectRepositoryProvider)
        .loadWorkspaceProjects(storagePath);
    state = _fromBundles(bundles);
  }

  static String? _normalizeOptionalText(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
  }

  static List<String> _normalizeStringList(List<String> raw) {
    return raw.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  Project createProject({
    required String name,
    required String milestone,
    required String description,
    String? problemStatement,
    String? scope,
    List<String> techStack = const [],
    String? targetAudience,
    String? architectureNotes,
    String? repositoryUrl,
    List<String> references = const [],
  }) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final timestamp = CalendarUtils.nowIsoTimestamp();

    final project = Project(
      id: 'proj-$nowMs',
      name: name.trim(),
      description: description.trim().isNotEmpty
          ? description.trim()
          : 'Local single-user project workspace.',
      milestone: milestone.trim().isNotEmpty ? milestone.trim() : 'v1.0',
      problemStatement: _normalizeOptionalText(problemStatement),
      scope: _normalizeOptionalText(scope),
      techStack: _normalizeStringList(techStack),
      targetAudience: _normalizeOptionalText(targetAudience),
      architectureNotes: _normalizeOptionalText(architectureNotes),
      repositoryUrl: _normalizeOptionalText(repositoryUrl),
      references: _normalizeStringList(references),
      createdAt: timestamp,
      updatedAt: timestamp,
    );

    _commitMutation(
      actionLabel: 'Create ${project.name}',
      nextDataState: WorkspaceState(
        projects: [...state.projects, project],
        sprints: state.sprints,
        items: state.items,
      ),
      persistProjectIds: [project.id],
    );
    return project;
  }

  bool updateProject(Project updated) {
    final existing = state.projectById(updated.id);
    if (existing == null || existing.id != updated.id) return false;

    final nextName = updated.name.trim().isNotEmpty
        ? updated.name.trim()
        : existing.name;
    final nextMilestone = updated.milestone.trim().isNotEmpty
        ? updated.milestone.trim()
        : existing.milestone;
    final nextDescription = updated.description.trim();
    final nextProblem = _normalizeOptionalText(updated.problemStatement);
    final nextScope = _normalizeOptionalText(updated.scope);
    final nextTechStack = _normalizeStringList(updated.techStack);
    final nextAudience = _normalizeOptionalText(updated.targetAudience);
    final nextArchNotes = _normalizeOptionalText(updated.architectureNotes);
    final nextRepoUrl = _normalizeOptionalText(updated.repositoryUrl);
    final nextRefs = _normalizeStringList(updated.references);

    if (existing.name == nextName &&
        existing.milestone == nextMilestone &&
        existing.description == nextDescription &&
        existing.problemStatement == nextProblem &&
        existing.scope == nextScope &&
        _listsEqual(existing.techStack, nextTechStack) &&
        existing.targetAudience == nextAudience &&
        existing.architectureNotes == nextArchNotes &&
        existing.repositoryUrl == nextRepoUrl &&
        _listsEqual(existing.references, nextRefs)) {
      return false;
    }

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final normalized = existing.copyWith(
      name: nextName,
      milestone: nextMilestone,
      description: nextDescription,
      problemStatement: nextProblem,
      clearProblemStatement: nextProblem == null,
      scope: nextScope,
      clearScope: nextScope == null,
      techStack: nextTechStack,
      targetAudience: nextAudience,
      clearTargetAudience: nextAudience == null,
      architectureNotes: nextArchNotes,
      clearArchitectureNotes: nextArchNotes == null,
      repositoryUrl: nextRepoUrl,
      clearRepositoryUrl: nextRepoUrl == null,
      references: nextRefs,
      updatedAt: timestamp,
    );

    final updatedProjects = state.projects
        .map((p) => p.id == normalized.id ? normalized : p)
        .toList();

    _commitMutation(
      actionLabel: 'Update ${normalized.name}',
      nextDataState: WorkspaceState(
        projects: updatedProjects,
        sprints: state.sprints,
        items: state.items,
      ),
      persistProjectIds: [normalized.id],
    );
    return true;
  }

  void closeProject(String projectId) {
    final proj = state.projectById(projectId);
    if (proj == null || proj.id != projectId || proj.isClosed) return;

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final updatedProjects = state.projects
        .map(
          (p) => p.id == projectId
              ? p.copyWith(closedAt: timestamp, updatedAt: timestamp)
              : p,
        )
        .toList();

    _commitMutation(
      actionLabel: 'Close ${proj.name}',
      nextDataState: WorkspaceState(
        projects: updatedProjects,
        sprints: state.sprints,
        items: state.items,
      ),
      persistProjectIds: [projectId],
    );
  }

  void reopenProject(String projectId) {
    final proj = state.projectById(projectId);
    if (proj == null || proj.id != projectId || !proj.isClosed) return;

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final updatedProjects = state.projects
        .map(
          (p) => p.id == projectId
              ? p.copyWith(clearClosedAt: true, updatedAt: timestamp)
              : p,
        )
        .toList();

    _commitMutation(
      actionLabel: 'Reopen ${proj.name}',
      nextDataState: WorkspaceState(
        projects: updatedProjects,
        sprints: state.sprints,
        items: state.items,
      ),
      persistProjectIds: [projectId],
    );
  }

  Sprint createSprint(String projectId) {
    final count =
        state.sprints.where((s) => s.projectId == projectId).length + 1;
    final timestamp = CalendarUtils.nowIsoTimestamp();
    final sprint = Sprint(
      id: 'spr-${DateTime.now().millisecondsSinceEpoch}',
      projectId: projectId,
      name: 'Sprint $count',
      goal: 'Focused sprint execution batch.',
      startDate: CalendarUtils.todayIsoDate(),
      endDate: CalendarUtils.isoDateOffset(14),
      state: SprintState.future,
      createdAt: timestamp,
    );

    _commitMutation(
      actionLabel: 'Create ${sprint.name}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(state.projects, projectId, timestamp),
        sprints: [...state.sprints, sprint],
        items: state.items,
      ),
      persistProjectIds: [projectId],
    );
    return sprint;
  }

  Sprint? startSprint(String sprintId) {
    Sprint? target;
    for (final s in state.sprints) {
      if (s.id == sprintId) target = s;
    }
    if (target == null) return null;

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final today = CalendarUtils.todayIsoDate();

    final updatedSprints = state.sprints.map((s) {
      if (s.projectId == target!.projectId && s.state == SprintState.active) {
        return s.copyWith(
          state: SprintState.closed,
          completedAt: timestamp,
          endDate: today,
        );
      }
      if (s.id == sprintId) {
        final started = s.copyWith(
          state: SprintState.active,
          startDate: today,
          startedAt: s.startedAt ?? timestamp,
          clearCompletedAt: true,
        );
        target = started;
        return started;
      }
      return s;
    }).toList();

    _commitMutation(
      actionLabel: 'Start ${target!.name}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(
          state.projects,
          target!.projectId,
          timestamp,
        ),
        sprints: updatedSprints,
        items: state.items,
      ),
      persistProjectIds: [target!.projectId],
    );
    return target;
  }

  Sprint? completeSprint(String sprintId) {
    Sprint? target;
    for (final s in state.sprints) {
      if (s.id == sprintId) target = s;
    }
    if (target == null) return null;

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final today = CalendarUtils.todayIsoDate();

    final updatedSprints = state.sprints.map((s) {
      if (s.id == sprintId) {
        final completed = s.copyWith(
          state: SprintState.closed,
          completedAt: timestamp,
          endDate: today,
        );
        target = completed;
        return completed;
      }
      return s;
    }).toList();

    final updatedItems = state.items.map((item) {
      if (item.sprintId == sprintId && item.status != IssueStatus.done) {
        return item.copyWith(
          clearSprintId: true,
          status: item.status == IssueStatus.inProgress
              ? IssueStatus.todo
              : item.status,
          updatedAt: timestamp,
        );
      }
      return item;
    }).toList();

    _commitMutation(
      actionLabel: 'Complete ${target!.name}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(
          state.projects,
          target!.projectId,
          timestamp,
        ),
        sprints: updatedSprints,
        items: updatedItems,
      ),
      persistProjectIds: [target!.projectId],
    );
    return target;
  }

  Sprint? reopenSprint(String sprintId) {
    Sprint? target;
    for (final s in state.sprints) {
      if (s.id == sprintId) target = s;
    }
    if (target == null || target.state != SprintState.closed) return null;

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final updatedSprints = state.sprints.map((s) {
      if (s.id == sprintId) {
        final reopened = s.copyWith(
          state: SprintState.future,
          clearCompletedAt: true,
        );
        target = reopened;
        return reopened;
      }
      return s;
    }).toList();

    _commitMutation(
      actionLabel: 'Reopen ${target!.name}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(
          state.projects,
          target!.projectId,
          timestamp,
        ),
        sprints: updatedSprints,
        items: state.items,
      ),
      persistProjectIds: [target!.projectId],
    );
    return target;
  }

  String? _validatedEpicParentId(String projectId, String? candidateParentId) {
    if (candidateParentId == null || candidateParentId.isEmpty) return null;
    final parent = state.itemById(candidateParentId);
    if (parent != null &&
        parent.projectId == projectId &&
        parent.type == IssueType.epic) {
      return parent.id;
    }
    return null;
  }

  WorkItem createWorkItem({
    required String projectId,
    String? sprintId,
    required IssueType type,
    String? parentId,
    required String title,
    String description = '',
    String technicalNotes = '',
    IssueStatus status = IssueStatus.backlog,
    IssuePriority priority = IssuePriority.medium,
    int points = 3,
    String? startDate,
    String? dueDate,
    List<String> labels = const [],
    List<AcceptanceCriterion> acceptanceCriteria = const [],
    List<String> dependsOn = const [],
    List<String> references = const [],
  }) {
    final prefix = ref.read(settingsProvider).defaultPrefix;
    final id = state.generateNextId(projectId, fallbackPrefix: prefix);
    final timestamp = CalendarUtils.nowIsoTimestamp();
    final isStarted =
        status == IssueStatus.inProgress || status == IssueStatus.review;
    final isClosed = status == IssueStatus.done;

    final effectiveSprintId =
        (!type.isEpic && sprintId != null && sprintId.isNotEmpty)
        ? sprintId
        : null;
    final effectiveParentId = type.isEpic
        ? null
        : _validatedEpicParentId(projectId, parentId);
    final effectivePoints = type.isEpic ? 0 : points;

    final item = WorkItem(
      id: id,
      projectId: projectId,
      sprintId: effectiveSprintId,
      type: type,
      parentId: effectiveParentId,
      title: title.trim(),
      description: description.trim(),
      technicalNotes: technicalNotes.trim(),
      status: status,
      priority: priority,
      points: effectivePoints,
      startDate: (startDate != null && startDate.trim().isNotEmpty)
          ? startDate.trim()
          : null,
      dueDate: (dueDate != null && dueDate.trim().isNotEmpty)
          ? dueDate.trim()
          : null,
      labels: labels,
      acceptanceCriteria: type.isEpic ? const [] : acceptanceCriteria,
      dependsOn: type.isEpic
          ? const []
          : dependsOn.where((d) => d != id).toList(),
      references: references,
      createdAt: timestamp,
      updatedAt: timestamp,
      startedAt: isStarted ? timestamp : null,
      closedAt: isClosed ? timestamp : null,
    );

    _commitMutation(
      actionLabel: 'Create ${item.id}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(state.projects, projectId, timestamp),
        sprints: state.sprints,
        items: [...state.items, item],
      ),
      persistProjectIds: [projectId],
    );
    return item;
  }

  static bool _listsEqual<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool updateWorkItem(WorkItem updated) {
    final validParentId = _validatedEpicParentId(
      updated.projectId,
      updated.parentId,
    );
    final normalized = updated.type.isEpic
        ? updated.copyWith(
            clearSprintId: true,
            clearParentId: true,
            points: 0,
            acceptanceCriteria: const [],
            dependsOn: const [],
          )
        : updated.copyWith(
            parentId: validParentId,
            clearParentId: validParentId == null,
            dependsOn: updated.dependsOn.where((d) => d != updated.id).toList(),
          );

    final existing = state.itemById(normalized.id);
    if (existing != null &&
        existing.title == normalized.title &&
        existing.description == normalized.description &&
        existing.technicalNotes == normalized.technicalNotes &&
        existing.status == normalized.status &&
        existing.priority == normalized.priority &&
        existing.points == normalized.points &&
        existing.type == normalized.type &&
        existing.sprintId == normalized.sprintId &&
        existing.parentId == normalized.parentId &&
        existing.startDate == normalized.startDate &&
        existing.dueDate == normalized.dueDate &&
        _listsEqual(existing.labels, normalized.labels) &&
        _listsEqual(
          existing.acceptanceCriteria,
          normalized.acceptanceCriteria,
        ) &&
        _listsEqual(existing.dependsOn, normalized.dependsOn) &&
        _listsEqual(existing.references, normalized.references)) {
      return false;
    }

    final timestamp = CalendarUtils.nowIsoTimestamp();

    final bool movedToActiveWork =
        normalized.status == IssueStatus.inProgress ||
        normalized.status == IssueStatus.review;
    final String? nextStartedAt =
        (normalized.startedAt ?? existing?.startedAt) ??
        (movedToActiveWork ? timestamp : null);

    final bool isNowDone = normalized.status == IssueStatus.done;
    final bool wasDone = existing?.status == IssueStatus.done;
    final String? nextClosedAt = isNowDone
        ? (wasDone
              ? (existing?.closedAt ?? normalized.closedAt ?? timestamp)
              : timestamp)
        : null;

    final stamped = normalized.copyWith(
      createdAt: normalized.createdAt ?? existing?.createdAt ?? timestamp,
      updatedAt: timestamp,
      startedAt: nextStartedAt,
      closedAt: nextClosedAt,
      clearClosedAt: !isNowDone,
    );

    final nextItems = state.items.map((i) {
      if (i.id == stamped.id) return stamped;
      if (existing != null &&
          existing.isEpic &&
          stamped.isStory &&
          i.parentId == stamped.id) {
        return i.copyWith(clearParentId: true, updatedAt: timestamp);
      }
      return i;
    }).toList();

    _commitMutation(
      actionLabel: 'Update ${stamped.id}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(
          state.projects,
          stamped.projectId,
          timestamp,
        ),
        sprints: state.sprints,
        items: nextItems,
      ),
      persistProjectIds: [stamped.projectId],
    );
    return true;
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

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final nextItems = state.items.where((i) => i.id != itemId).map((i) {
      var next = i;
      var changed = false;
      if (i.parentId == itemId) {
        next = next.copyWith(clearParentId: true);
        changed = true;
      }
      if (i.dependsOn.contains(itemId)) {
        next = next.copyWith(
          dependsOn: i.dependsOn.where((d) => d != itemId).toList(),
        );
        changed = true;
      }
      return changed ? next.copyWith(updatedAt: timestamp) : i;
    }).toList();

    _commitMutation(
      actionLabel: 'Delete ${target.id}',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(
          state.projects,
          target.projectId,
          timestamp,
        ),
        sprints: state.sprints,
        items: nextItems,
      ),
      persistProjectIds: [target.projectId],
    );
  }

  void importMappedItems(String projectId, List<WorkItem> importedItems) {
    if (importedItems.isEmpty) return;

    final timestamp = CalendarUtils.nowIsoTimestamp();
    final stampedItems = importedItems
        .map(
          (i) => i.copyWith(
            clearSprintId: i.isEpic,
            clearParentId: i.isEpic,
            points: i.isEpic ? 0 : i.points,
            createdAt: i.createdAt ?? timestamp,
            updatedAt: i.updatedAt ?? timestamp,
          ),
        )
        .toList();

    _commitMutation(
      actionLabel: 'Import ${stampedItems.length} items',
      nextDataState: WorkspaceState(
        projects: _touchProjectTimestamp(state.projects, projectId, timestamp),
        sprints: state.sprints,
        items: [...state.items, ...stampedItems],
      ),
      persistProjectIds: [projectId],
    );
  }
}

final workspaceProvider = NotifierProvider<WorkspaceNotifier, WorkspaceState>(
  WorkspaceNotifier.new,
);
