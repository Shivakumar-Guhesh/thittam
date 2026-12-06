import 'dart:io';

import '../constants/workspace_constants.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/sprint.dart';
import '../models/work_item.dart';
import 'local_file_storage.dart';

class ProjectBundle {
  final Project project;
  final List<Sprint> sprints;
  final List<WorkItem> items;

  const ProjectBundle({
    required this.project,
    required this.sprints,
    required this.items,
  });

  /// Normalizes legacy 4-tier hierarchies (Task / Sub-Task) into Project -> Epic -> Story.
  static List<WorkItem> _normalizeHierarchy(List<WorkItem> parsed) {
    final byId = {for (final item in parsed) item.id: item};
    return parsed.map((item) {
      if (item.type == IssueType.epic) {
        return item.copyWith(
          clearSprintId: true,
          clearParentId: true,
          points: 0,
        );
      }

      if (item.parentId == null) return item;

      String? currentParentId = item.parentId;
      final visited = <String>{item.id};
      String? epicAncestorId;
      while (currentParentId != null && visited.add(currentParentId)) {
        final parent = byId[currentParentId];
        if (parent == null) break;
        if (parent.type == IssueType.epic) {
          epicAncestorId = parent.id;
          break;
        }
        currentParentId = parent.parentId;
      }

      if (epicAncestorId != item.parentId) {
        return item.copyWith(
          parentId: epicAncestorId,
          clearParentId: epicAncestorId == null,
        );
      }
      return item;
    }).toList();
  }

  factory ProjectBundle.fromJson(Map<String, dynamic> json) {
    final project = Project.fromJson(
      json['project'] as Map<String, dynamic>? ?? {},
    );
    final rawSprints = json['sprints'] as List<dynamic>? ?? const [];
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    final parsedItems = rawItems
        .whereType<Map<String, dynamic>>()
        .map(WorkItem.fromJson)
        .toList();

    return ProjectBundle(
      project: project,
      sprints: rawSprints
          .whereType<Map<String, dynamic>>()
          .map(Sprint.fromJson)
          .toList(),
      items: _normalizeHierarchy(parsedItems),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schema': 'thittam.project.v1',
      'project': project.toJson(),
      'sprints': sprints.map((s) => s.toJson()).toList(),
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}

class ProjectRepository {
  final LocalFileStorage _storage;
  final Map<String, String> _loadedPathsByProjectId = {};

  ProjectRepository(this._storage);

  String _join(String a, String b) {
    final sep = Platform.pathSeparator;
    return a.endsWith(sep) ? '$a$b' : '$a$sep$b';
  }

  String _projectsDir(String storagePath) =>
      _join(storagePath, WorkspaceConstants.projectsSubDir);

  String _projectFilePath(String storagePath, String projectId) {
    final safeId = projectId.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    final fileName = '${safeId.isEmpty ? 'project' : safeId}.json';
    return _join(_projectsDir(storagePath), fileName);
  }

  Future<List<ProjectBundle>> loadWorkspaceProjects(String storagePath) async {
    final dirPath = _projectsDir(storagePath);
    await _storage.ensureDirectory(dirPath);

    final files = await _storage.listJsonFiles(dirPath);
    if (files.isEmpty) {
      return [];
    }

    _loadedPathsByProjectId.clear();
    final bundles = <ProjectBundle>[];
    for (final file in files) {
      try {
        final json = await _storage.readJsonFile(file.path);
        if (json != null && json['project'] is Map<String, dynamic>) {
          final bundle = ProjectBundle.fromJson(json);
          if (bundle.project.id.isNotEmpty) {
            _loadedPathsByProjectId[bundle.project.id] = file.path;
          }
          bundles.add(bundle);
        }
      } catch (_) {
        // Skip malformed files without crashing the rest of the workspace
      }
    }

    return bundles;
  }

  Future<void> saveProjectBundle(
    String storagePath,
    ProjectBundle bundle,
  ) async {
    final filePath = _projectFilePath(storagePath, bundle.project.id);
    await _storage.writeJsonAtomically(filePath, bundle.toJson());

    final previousPath = _loadedPathsByProjectId[bundle.project.id];
    if (previousPath != null && previousPath != filePath) {
      await _storage.deleteFileIfExists(previousPath);
    }
    _loadedPathsByProjectId[bundle.project.id] = filePath;
  }

  Future<void> deleteProjectBundle(String storagePath, String projectId) async {
    final filePath = _projectFilePath(storagePath, projectId);
    await _storage.deleteFileIfExists(filePath);
    final previousPath = _loadedPathsByProjectId.remove(projectId);
    if (previousPath != null && previousPath != filePath) {
      await _storage.deleteFileIfExists(previousPath);
    }
  }
}
