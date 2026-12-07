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
  final String technicalNotes;
  final IssuePriority priority;
  final int points;
  final IssueStatus status;
  final String? startDate;
  final String? dueDate;
  final List<String> labels;
  final List<AcceptanceCriterion> acceptanceCriteria;
  final List<String> dependsOn;
  final List<String> references;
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
    this.technicalNotes = '',
    required this.priority,
    required this.points,
    required this.status,
    this.startDate,
    this.dueDate,
    required this.labels,
    this.acceptanceCriteria = const [],
    this.dependsOn = const [],
    this.references = const [],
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
      technicalNotes: technicalNotes,
      status: status,
      priority: priority,
      points: points,
      startDate: startDate,
      dueDate: dueDate,
      labels: labels,
      acceptanceCriteria: acceptanceCriteria,
      dependsOn: dependsOn,
      references: references,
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
    'description': 'Structured Project -> Epic -> Story work plan. Epics group initiatives; all actual execution work, story points, acceptance criteria, and dependencies live at the Story level. New items default to Backlog; use To Do only for stories explicitly ready to be picked up. Permanent IDs and event timestamps are assigned automatically on import.',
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
        'description': 'Ordered list of EPIC and STORY items (list EPICs before their child STORY items).',
        'items': {
          'type': 'object',
          'required': ['temp_id', 'type', 'title'],
          'additionalProperties': false,
          'properties': {
            'temp_id': {
              'type': 'string',
              'minLength': 1,
              'description': 'Unique temporary identifier within this payload (e.g. "tmp_epic_1"). Used by child stories in parent_temp_id and depends_on_temp_ids.',
            },
            'type': {
              'type': 'string',
              'enum': ['EPIC', 'STORY'],
              'description': 'Hierarchy tier: EPIC (container) or STORY (executable work item).',
            },
            'parent_temp_id': {
              'type': ['string', 'null'],
              'description': 'For STORY items: temp_id of the parent EPIC within this payload, or null for standalone stories. Always null for EPICs.',
            },
            'title': {
              'type': 'string',
              'minLength': 1,
              'description': 'Concise summary title of the epic or story.',
            },
            'description': {
              'type': 'string',
              'description':
                  'Problem statement, user value, or context for this item.',
            },
            'technical_notes': {
              'type': 'string',
              'description': 'Optional implementation notes, architecture hints, or constraints.',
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
              'description': 'Story points effort estimate (used for STORY items; 0 for EPICs).',
            },
            'status': {
              'type': 'string',
              'enum': IssueStatus.values.map((s) => s.label).toList(),
              'default': IssueStatus.backlog.label,
              'description': 'Workflow state. Defaults to Backlog; use To Do only for stories explicitly ready to be picked.',
            },
            'start_date': {
              'type': ['string', 'null'],
              'format': 'date',
              'pattern': r'^\d{4}-\d{2}-\d{2}$',
              'description': 'Optional target start date in YYYY-MM-DD format.',
            },
            'due_date': {
              'type': ['string', 'null'],
              'format': 'date',
              'pattern': r'^\d{4}-\d{2}-\d{2}$',
              'description': 'Optional target due date in YYYY-MM-DD format.',
            },
            'acceptance_criteria': {
              'type': 'array',
              'items': {'type': 'string'},
              'description':
                  'Verifiable acceptance criteria checklist for STORY items.',
            },
            'depends_on_temp_ids': {
              'type': 'array',
              'items': {'type': 'string'},
              'description': 'temp_ids (or existing project IDs) of prerequisite STORY items that must complete before this STORY.',
            },
            'labels': {
              'type': 'array',
              'items': {'type': 'string'},
              'description': 'Optional lowercase tags/labels.',
            },
            'references': {
              'type': 'array',
              'items': {'type': 'string'},
              'description':
                  'Optional file paths, spec links, or reference URLs.',
            },
          },
        },
      },
    },
  };

  static String get prettyJsonSchema =>
      const JsonEncoder.withIndent('  ').convert(jsonSchema);

  static String buildLlmPrompt() {
    return '''Break down my project/feature into a structured Project -> Epic -> Story work plan (where all actual work, story points, acceptance criteria, and dependencies live on STORY items, and new items start in Backlog unless explicitly ready for To Do) and return ONLY valid JSON (no markdown fences, no commentary) conforming strictly to the following JSON Schema:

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
    final tempToType = <String, IssueType>{};
    final tempToRawParent = <String, String?>{};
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
      final parsedType = IssueType.fromString(entry['type'] as String?);
      tempToPerm[effectiveTempId] = '$cleanPrefix-${nextNum++}';
      tempToType[effectiveTempId] = parsedType;
      tempToRawParent[effectiveTempId] = (entry['parent_temp_id'] as String?)
          ?.trim();
      normalizedRaw.add({
        ...entry,
        '_effective_temp_id': effectiveTempId,
        '_effective_type': parsedType,
      });
    }

    final existingProjectIds = existingItems
        .where((i) => i.projectId == targetProject.id)
        .map((i) => i.id)
        .toSet();

    final now = CalendarUtils.nowIsoTimestamp();
    final mappedItems = <MappedImportItem>[];
    final warnings = <String>[];

    String? resolveEpicParent(
      String tempId,
      String permanentId,
      String? rawParentTempId,
    ) {
      if (rawParentTempId == null || rawParentTempId.isEmpty) return null;
      if (!tempToPerm.containsKey(rawParentTempId)) {
        warnings.add(
          '$permanentId ($tempId) references unknown parent_temp_id "$rawParentTempId" — imported as standalone story.',
        );
        return null;
      }

      // Walk upward if a legacy payload nested Story -> Story -> Epic.
      String? cursor = rawParentTempId;
      final visited = <String>{tempId};
      while (cursor != null && visited.add(cursor)) {
        if (tempToType[cursor] == IssueType.epic) {
          if (cursor != rawParentTempId) {
            warnings.add(
              '$permanentId ($tempId) nested under non-Epic "$rawParentTempId" — linked directly to ancestor Epic ${tempToPerm[cursor]}.',
            );
          }
          return tempToPerm[cursor];
        }
        cursor = tempToRawParent[cursor];
      }

      warnings.add(
        '$permanentId ($tempId) parent "$rawParentTempId" is not an EPIC — imported as standalone story.',
      );
      return null;
    }

    List<String> parseStringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    for (final raw in normalizedRaw) {
      final tempId = raw['_effective_temp_id'] as String;
      final type = raw['_effective_type'] as IssueType;
      final permanentId = tempToPerm[tempId]!;
      final rawParentTempId = (raw['parent_temp_id'] as String?)?.trim();

      String? parentPermanentId;
      String? orphanedParent;
      if (type.isEpic) {
        if (rawParentTempId != null && rawParentTempId.isNotEmpty) {
          warnings.add(
            '$permanentId ($tempId) is an EPIC — parent_temp_id "$rawParentTempId" ignored (Epics sit directly under Project).',
          );
        }
      } else {
        parentPermanentId = resolveEpicParent(
          tempId,
          permanentId,
          rawParentTempId,
        );
        if (rawParentTempId != null &&
            rawParentTempId.isNotEmpty &&
            parentPermanentId == null) {
          orphanedParent = rawParentTempId;
        }
      }

      final rawCriteria = raw['acceptance_criteria'];
      final acceptanceCriteria = (type.isStory && rawCriteria is List)
          ? rawCriteria
                .map(AcceptanceCriterion.tryParse)
                .whereType<AcceptanceCriterion>()
                .toList()
          : const <AcceptanceCriterion>[];

      final rawDeps = parseStringList(
        raw['depends_on_temp_ids'] ?? raw['depends_on'],
      );
      final resolvedDeps = <String>[];
      if (type.isStory) {
        for (final dep in rawDeps) {
          if (dep == tempId || dep == permanentId) continue;
          if (tempToPerm.containsKey(dep)) {
            final resolved = tempToPerm[dep]!;
            if (!resolvedDeps.contains(resolved)) resolvedDeps.add(resolved);
          } else if (existingProjectIds.contains(dep)) {
            if (!resolvedDeps.contains(dep)) resolvedDeps.add(dep);
          } else {
            warnings.add(
              '$permanentId ($tempId) references unknown dependency "$dep" — skipped.',
            );
          }
        }
      }

      final rawStart = (raw['start_date'] as String?)?.trim();
      final rawDue = (raw['due_date'] as String?)?.trim();
      final status = IssueStatus.fromString(raw['status'] as String?);

      mappedItems.add(
        MappedImportItem(
          tempId: tempId,
          permanentId: permanentId,
          projectId: targetProject.id,
          type: type,
          parentPermanentId: parentPermanentId,
          orphanedParentTempId: orphanedParent,
          title: (raw['title'] as String?)?.trim().isNotEmpty == true
              ? (raw['title'] as String).trim()
              : 'Untitled Imported Entity',
          description: (raw['description'] as String?)?.trim() ?? '',
          technicalNotes: (raw['technical_notes'] as String?)?.trim() ?? '',
          priority: IssuePriority.fromString(raw['priority'] as String?),
          points: type.isEpic ? 0 : ((raw['points'] as num?)?.toInt() ?? 2),
          status: status,
          startDate: (rawStart != null && rawStart.isNotEmpty)
              ? rawStart
              : null,
          dueDate: (rawDue != null && rawDue.isNotEmpty) ? rawDue : null,
          labels: parseStringList(raw['labels']),
          acceptanceCriteria: acceptanceCriteria,
          dependsOn: resolvedDeps,
          references: parseStringList(raw['references']),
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
