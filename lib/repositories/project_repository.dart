import 'dart:io';

import '../constants/workspace_constants.dart';
import '../models/project.dart';
import '../models/sprint.dart';
import '../models/work_item.dart';
import 'local_file_storage.dart';
import 'seed_data_repository.dart';

class ProjectBundle {
  final Project project;
  final List<Sprint> sprints;
  final List<WorkItem> items;

  const ProjectBundle({
    required this.project,
    required this.sprints,
    required this.items,
  });

  factory ProjectBundle.fromJson(Map<String, dynamic> json) {
    final project = Project.fromJson(
      json['project'] as Map<String, dynamic>? ?? {},
    );
    final rawSprints = json['sprints'] as List<dynamic>? ?? const [];
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    return ProjectBundle(
      project: project,
      sprints: rawSprints
          .whereType<Map<String, dynamic>>()
          .map(Sprint.fromJson)
          .toList(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(WorkItem.fromJson)
          .toList(),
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

  ProjectRepository(this._storage);

  String _join(String a, String b) {
    final sep = Platform.pathSeparator;
    return a.endsWith(sep) ? '$a$b' : '$a$sep$b';
  }

  String _projectsDir(String storagePath) =>
      _join(storagePath, WorkspaceConstants.projectsSubDir);

  String _projectFilePath(String storagePath, String projectKey) {
    final safeKey = projectKey.trim().toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9_-]'),
      '',
    );
    final fileName = '${safeKey.isEmpty ? 'PROJECT' : safeKey}.json';
    return _join(_projectsDir(storagePath), fileName);
  }

  Future<List<ProjectBundle>> loadWorkspaceProjects(String storagePath) async {
    final dirPath = _projectsDir(storagePath);
    await _storage.ensureDirectory(dirPath);

    final files = await _storage.listJsonFiles(dirPath);
    if (files.isEmpty) {
      return seedDemoWorkspace(storagePath);
    }

    final bundles = <ProjectBundle>[];
    for (final file in files) {
      try {
        final json = await _storage.readJsonFile(file.path);
        if (json != null && json['project'] is Map<String, dynamic>) {
          bundles.add(ProjectBundle.fromJson(json));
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
    final filePath = _projectFilePath(storagePath, bundle.project.key);
    await _storage.writeJsonAtomically(filePath, bundle.toJson());
  }

  Future<void> deleteProjectBundle(
    String storagePath,
    String projectKey,
  ) async {
    final filePath = _projectFilePath(storagePath, projectKey);
    await _storage.deleteFileIfExists(filePath);
  }

  Future<List<ProjectBundle>> seedDemoWorkspace(String storagePath) async {
    final dirPath = _projectsDir(storagePath);
    await _storage.ensureDirectory(dirPath);

    final existingFiles = await _storage.listJsonFiles(dirPath);
    for (final file in existingFiles) {
      await _storage.deleteFileIfExists(file.path);
    }

    final demoBundles = SeedDataRepository.buildDemoBundles();
    for (final bundle in demoBundles) {
      await saveProjectBundle(storagePath, bundle);
    }
    return demoBundles;
  }
}
