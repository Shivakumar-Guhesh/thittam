import 'dart:convert';

import '../constants/workspace_constants.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/work_item.dart';

class MappedImportItem {
  final String tempId;
  final String permanentId;
  final String projectId;
  final IssueType type;
  final String? parentPermanentId;
  final String? orphanedParentTempId;
  final String title;
  final String description;
  final IssuePriority priority;
  final int points;
  final IssueStatus status;
  final String? dueDate;
  final List<String> labels;

  const MappedImportItem({
    required this.tempId,
    required this.permanentId,
    required this.projectId,
    required this.type,
    this.parentPermanentId,
    this.orphanedParentTempId,
    required this.title,
    required this.description,
    required this.priority,
    required this.points,
    required this.status,
    this.dueDate,
    required this.labels,
  });

  WorkItem toWorkItem() {
    return WorkItem(
      id: permanentId,
      projectId: projectId,
      sprintId: null,
      type: type,
      parentId: parentPermanentId,
      title: title,
      description: description,
      status: status,
      priority: priority,
      points: points,
      dueDate: dueDate,
      labels: labels,
    );
  }
}

class ImportValidationResult {
  final String targetProjectId;
  final String? planTitle;
  final List<MappedImportItem> mappedItems;
  final List<String> warnings;
  final String? error;

  const ImportValidationResult({
    required this.targetProjectId,
    this.planTitle,
    this.mappedItems = const [],
    this.warnings = const [],
    this.error,
  });

  bool get isValid => error == null && mappedItems.isNotEmpty;
}

class LlmImportSchema {
  static ImportValidationResult validateAndMap({
    required String rawJson,
    required Project targetProject,
    required List<WorkItem> existingItems,
  }) {
    if (rawJson.trim().isEmpty) {
      return ImportValidationResult(
        targetProjectId: targetProject.id,
        error: 'Payload is empty. Paste a valid JSON plan to validate.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      return ImportValidationResult(
        targetProjectId: targetProject.id,
        error: 'Invalid JSON syntax: ${e.message}',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return ImportValidationResult(
        targetProjectId: targetProject.id,
        error: 'Root payload must be a JSON object.',
      );
    }

    final rawItems = decoded['items'];
    if (rawItems is! List || rawItems.isEmpty) {
      return ImportValidationResult(
        targetProjectId: targetProject.id,
        error: 'Payload must contain a non-empty "items" array.',
      );
    }

    // Determine next sequential key number for target project
    final prefix = '${targetProject.key}-';
    final existingNums = existingItems
        .where((i) => i.id.startsWith(prefix))
        .map((i) => int.tryParse(i.id.split('-').last))
        .whereType<int>()
        .toList();

    int nextNum = existingNums.isEmpty
        ? WorkspaceConstants.defaultStartingIssueNumber
        : existingNums.reduce((a, b) => a > b ? a : b) + 1;

    final tempToPerm = <String, String>{};
    final normalizedRaw = <Map<String, dynamic>>[];

    for (final entry in rawItems) {
      if (entry is! Map<String, dynamic>) {
        return ImportValidationResult(
          targetProjectId: targetProject.id,
          error: 'Every element in "items" must be a JSON object.',
        );
      }
      final tempId = (entry['temp_id'] as String?)?.trim();
      final effectiveTempId = (tempId != null && tempId.isNotEmpty)
          ? tempId
          : 'tmp_$nextNum';
      tempToPerm[effectiveTempId] = '${targetProject.key}-${nextNum++}';
      normalizedRaw.add({...entry, '_effective_temp_id': effectiveTempId});
    }

    final mappedItems = <MappedImportItem>[];
    final warnings = <String>[];

    for (final raw in normalizedRaw) {
      final tempId = raw['_effective_temp_id'] as String;
      final permanentId = tempToPerm[tempId]!;
      final rawParentTempId = (raw['parent_temp_id'] as String?)?.trim();

      String? parentPermanentId;
      String? orphanedParent;
      if (rawParentTempId != null && rawParentTempId.isNotEmpty) {
        if (tempToPerm.containsKey(rawParentTempId)) {
          parentPermanentId = tempToPerm[rawParentTempId];
        } else {
          orphanedParent = rawParentTempId;
          warnings.add(
            '$permanentId ($tempId) references unknown parent_temp_id "$rawParentTempId" — imported as root item.',
          );
        }
      }

      final rawLabels = raw['labels'];
      final labels = rawLabels is List
          ? rawLabels
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList()
          : <String>[];

      final rawDue = (raw['due_date'] as String?)?.trim();

      mappedItems.add(
        MappedImportItem(
          tempId: tempId,
          permanentId: permanentId,
          projectId: targetProject.id,
          type: IssueType.fromString(raw['type'] as String?),
          parentPermanentId: parentPermanentId,
          orphanedParentTempId: orphanedParent,
          title: (raw['title'] as String?)?.trim().isNotEmpty == true
              ? (raw['title'] as String).trim()
              : 'Untitled Imported Entity',
          description: (raw['description'] as String?)?.trim() ?? '',
          priority: IssuePriority.fromString(raw['priority'] as String?),
          points: (raw['points'] as num?)?.toInt() ?? 2,
          status: IssueStatus.fromString(raw['status'] as String?),
          dueDate: (rawDue != null && rawDue.isNotEmpty) ? rawDue : null,
          labels: labels,
        ),
      );
    }

    return ImportValidationResult(
      targetProjectId: targetProject.id,
      planTitle: (decoded['plan_title'] as String?)?.trim(),
      mappedItems: mappedItems,
      warnings: warnings,
    );
  }
}
