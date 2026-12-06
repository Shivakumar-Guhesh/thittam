import 'enums.dart';

class WorkItem {
  final String id;
  final String projectId;
  final String? sprintId;
  final IssueType type;
  final String? parentId;
  final String title;
  final String description;
  final IssueStatus status;
  final IssuePriority priority;
  final int points;
  final String? dueDate;
  final List<String> labels;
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
    this.status = IssueStatus.todo,
    this.priority = IssuePriority.medium,
    this.points = 0,
    this.dueDate,
    this.labels = const [],
    this.createdAt,
    this.updatedAt,
    this.startedAt,
    this.closedAt,
  });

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
    IssueStatus? status,
    IssuePriority? priority,
    int? points,
    String? dueDate,
    bool clearDueDate = false,
    List<String>? labels,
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
      status: status ?? this.status,
      priority: priority ?? this.priority,
      points: points ?? this.points,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      labels: labels ?? this.labels,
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

  factory WorkItem.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['labels'];
    final parsedLabels = rawLabels is List
        ? rawLabels
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];

    return WorkItem(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      sprintId: json['sprintId'] as String?,
      type: IssueType.fromString(json['type'] as String?),
      parentId: json['parentId'] as String?,
      title: json['title'] as String? ?? 'Untitled Issue',
      description: json['description'] as String? ?? '',
      status: IssueStatus.fromString(json['status'] as String?),
      priority: IssuePriority.fromString(json['priority'] as String?),
      points: (json['points'] as num?)?.toInt() ?? 0,
      dueDate: _cleanString(json['dueDate']),
      labels: parsedLabels,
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
      'status': status.label,
      'priority': priority.label,
      'points': points,
      'dueDate': dueDate,
      'labels': labels,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'startedAt': startedAt,
      'closedAt': closedAt,
    };
  }
}
