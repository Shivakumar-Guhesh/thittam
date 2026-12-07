import 'enums.dart';

class AcceptanceCriterion {
  final String text;
  final bool done;

  const AcceptanceCriterion({required this.text, this.done = false});

  AcceptanceCriterion copyWith({String? text, bool? done}) {
    return AcceptanceCriterion(
      text: text ?? this.text,
      done: done ?? this.done,
    );
  }

  static AcceptanceCriterion? tryParse(dynamic raw) {
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      return AcceptanceCriterion(text: trimmed);
    }
    if (raw is Map) {
      final rawText = (raw['text'] ?? raw['description'] ?? raw['title'] ?? '')
          .toString()
          .trim();
      if (rawText.isEmpty) return null;
      final isDone = raw['done'] == true || raw['completed'] == true;
      return AcceptanceCriterion(text: rawText, done: isDone);
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'done': done};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcceptanceCriterion &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          done == other.done;

  @override
  int get hashCode => Object.hash(text, done);
}

class WorkItem {
  final String id;
  final String projectId;
  final String? sprintId;
  final IssueType type;
  final String? parentId;
  final String title;
  final String description;
  final String technicalNotes;
  final IssueStatus status;
  final IssuePriority priority;
  final int points;
  final String? startDate;
  final String? dueDate;
  final List<String> labels;
  final List<AcceptanceCriterion> acceptanceCriteria;
  final List<String> dependsOn;
  final List<String> references;
  final String? createdAt;
  final String? updatedAt;
  final String? startedAt;
  final String? closedAt;

  const WorkItem({
    required this.id,
    required this.projectId,
    this.sprintId,
    required this.type,
    this.parentId,
    required this.title,
    this.description = '',
    this.technicalNotes = '',
    this.status = IssueStatus.backlog,
    this.priority = IssuePriority.medium,
    this.points = 0,
    this.startDate,
    this.dueDate,
    this.labels = const [],
    this.acceptanceCriteria = const [],
    this.dependsOn = const [],
    this.references = const [],
    this.createdAt,
    this.updatedAt,
    this.startedAt,
    this.closedAt,
  });

  bool get isEpic => type == IssueType.epic;
  bool get isStory => type == IssueType.story;
  int get completedCriteriaCount =>
      acceptanceCriteria.where((c) => c.done).length;

  WorkItem copyWith({
    String? id,
    String? projectId,
    String? sprintId,
    bool clearSprintId = false,
    IssueType? type,
    String? parentId,
    bool clearParentId = false,
    String? title,
    String? description,
    String? technicalNotes,
    IssueStatus? status,
    IssuePriority? priority,
    int? points,
    String? startDate,
    bool clearStartDate = false,
    String? dueDate,
    bool clearDueDate = false,
    List<String>? labels,
    List<AcceptanceCriterion>? acceptanceCriteria,
    List<String>? dependsOn,
    List<String>? references,
    String? createdAt,
    String? updatedAt,
    String? startedAt,
    bool clearStartedAt = false,
    String? closedAt,
    bool clearClosedAt = false,
  }) {
    return WorkItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      sprintId: clearSprintId ? null : (sprintId ?? this.sprintId),
      type: type ?? this.type,
      parentId: clearParentId ? null : (parentId ?? this.parentId),
      title: title ?? this.title,
      description: description ?? this.description,
      technicalNotes: technicalNotes ?? this.technicalNotes,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      points: points ?? this.points,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      labels: labels ?? this.labels,
      acceptanceCriteria: acceptanceCriteria ?? this.acceptanceCriteria,
      dependsOn: dependsOn ?? this.dependsOn,
      references: references ?? this.references,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      closedAt: clearClosedAt ? null : (closedAt ?? this.closedAt),
    );
  }

  static String? _cleanString(dynamic raw) {
    final s = (raw as String?)?.trim();
    return (s != null && s.isNotEmpty) ? s : null;
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  factory WorkItem.fromJson(Map<String, dynamic> json) {
    final type = IssueType.fromString(json['type'] as String?);
    final rawCriteria =
        json['acceptanceCriteria'] ?? json['acceptance_criteria'];
    final parsedCriteria = rawCriteria is List
        ? rawCriteria
              .map(AcceptanceCriterion.tryParse)
              .whereType<AcceptanceCriterion>()
              .toList()
        : const <AcceptanceCriterion>[];

    return WorkItem(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      sprintId: type.isEpic ? null : _cleanString(json['sprintId']),
      type: type,
      parentId: type.isEpic ? null : _cleanString(json['parentId']),
      title: json['title'] as String? ?? 'Untitled Issue',
      description: json['description'] as String? ?? '',
      technicalNotes:
          (json['technicalNotes'] ?? json['technical_notes']) as String? ?? '',
      status: IssueStatus.fromString(json['status'] as String?),
      priority: IssuePriority.fromString(json['priority'] as String?),
      points: type.isEpic ? 0 : ((json['points'] as num?)?.toInt() ?? 0),
      startDate: _cleanString(json['startDate'] ?? json['start_date']),
      dueDate: _cleanString(json['dueDate'] ?? json['due_date']),
      labels: _parseStringList(json['labels']),
      acceptanceCriteria: parsedCriteria,
      dependsOn: _parseStringList(json['dependsOn'] ?? json['depends_on']),
      references: _parseStringList(json['references']),
      createdAt: _cleanString(json['createdAt']),
      updatedAt: _cleanString(json['updatedAt']),
      startedAt: _cleanString(json['startedAt']),
      closedAt: _cleanString(json['closedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'sprintId': sprintId,
      'type': type.label,
      'parentId': parentId,
      'title': title,
      'description': description,
      'technicalNotes': technicalNotes,
      'status': status.label,
      'priority': priority.label,
      'points': points,
      'startDate': startDate,
      'dueDate': dueDate,
      'labels': labels,
      'acceptanceCriteria': acceptanceCriteria.map((c) => c.toJson()).toList(),
      'dependsOn': dependsOn,
      'references': references,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'startedAt': startedAt,
      'closedAt': closedAt,
    };
  }
}
