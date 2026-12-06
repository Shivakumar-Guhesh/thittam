import 'dart:convert';

import '../constants/workspace_constants.dart';
import '../models/enums.dart';
import '../models/project.dart';
import '../models/work_item.dart';
import '../shared/utils/calendar_utils.dart';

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
  final String createdAt;
  final String updatedAt;
  final String? startedAt;
  final String? closedAt;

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
    required this.createdAt,
    required this.updatedAt,
    this.startedAt,
    this.closedAt,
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
      createdAt: createdAt,
      updatedAt: updatedAt,
      startedAt: startedAt,
      closedAt: closedAt,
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
  static Map<String, dynamic> get jsonSchema => {
    r'$schema': 'https://json-schema.org/draft/2020-12/schema',
    'title': 'ThittamWorkPlanImport',
    'description': 'Structured hierarchical work plan for importing Epics, Stories, Tasks, and Sub-tasks. Permanent IDs and event timestamps are assigned automatically on import.',
    'type': 'object',
    'required': ['items'],
    'additionalProperties': false,
    'properties': {
      'plan_title': {
        'type': 'string',
        'description': 'Short descriptive title for this imported plan.',
      },
      'items': {
        'type': 'array',
        'minItems': 1,
        'description': 'Ordered list of work items (list parents before children when possible).',
        'items': {
          'type': 'object',
          'required': ['temp_id', 'type', 'title'],
          'additionalProperties': false,
          'properties': {
            'temp_id': {
              'type': 'string',
              'minLength': 1,
              'description': 'Unique temporary identifier within this payload (e.g. "tmp_epic_1"). Used by child items in parent_temp_id.',
            },
            'type': {
              'type': 'string',
              'enum': ['EPIC', 'STORY', 'TASK', 'SUB-TASK'],
              'description': 'Hierarchy tier of the work item.',
            },
            'parent_temp_id': {
              'type': ['string', 'null'],
              'description': 'temp_id of the parent item within this payload, or null for root items.',
            },
            'title': {
              'type': 'string',
              'minLength': 1,
              'description': 'Concise summary title of the work item.',
            },
            'description': {
              'type': 'string',
              'description':
                  'Detailed acceptance criteria, technical notes, or context.',
            },
            'priority': {
              'type': 'string',
              'enum': IssuePriority.values.map((p) => p.label).toList(),
              'default': IssuePriority.medium.label,
            },
            'points': {
              'type': 'integer',
              'minimum': 0,
              'default': 2,
              'description': 'Story points effort estimate.',
            },
            'status': {
              'type': 'string',
              'enum': IssueStatus.values.map((s) => s.label).toList(),
              'default': IssueStatus.todo.label,
            },
            'due_date': {
              'type': ['string', 'null'],
              'format': 'date',
              'pattern': r'^\d{4}-\d{2}-\d{2}$',
              'description': 'Optional target due date in YYYY-MM-DD format.',
            },
            'labels': {
              'type': 'array',
              'items': {'type': 'string'},
              'description': 'Optional lowercase tags/labels.',
            },
          },
        },
      },
    },
  };

  static String get prettyJsonSchema =>
      const JsonEncoder.withIndent('  ').convert(jsonSchema);

  static String buildLlmPrompt() {
    return '''Break down my project/feature into a structured work plan and return ONLY valid JSON (no markdown fences, no commentary) conforming strictly to the following JSON Schema:

$prettyJsonSchema''';
  }

  static ImportValidationResult validateAndMap({
    required String rawJson,
    required Project targetProject,
    required List<WorkItem> existingItems,
    String issuePrefix = WorkspaceConstants.defaultProjectPrefix,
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

    final cleanPrefix = issuePrefix.trim().isNotEmpty
        ? issuePrefix.trim().toUpperCase()
        : WorkspaceConstants.defaultProjectPrefix;
    final prefixDash = '$cleanPrefix-';
    final existingNums = existingItems
        .where((i) => i.id.startsWith(prefixDash))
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
      tempToPerm[effectiveTempId] = '$cleanPrefix-${nextNum++}';
      normalizedRaw.add({...entry, '_effective_temp_id': effectiveTempId});
    }

    final now = CalendarUtils.nowIsoTimestamp();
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
      final status = IssueStatus.fromString(raw['status'] as String?);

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
          status: status,
          dueDate: (rawDue != null && rawDue.isNotEmpty) ? rawDue : null,
          labels: labels,
          createdAt: now,
          updatedAt: now,
          startedAt:
              (status == IssueStatus.inProgress || status == IssueStatus.review)
              ? now
              : null,
          closedAt: status == IssueStatus.done ? now : null,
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
