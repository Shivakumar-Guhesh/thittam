import 'enums.dart';

class Sprint {
  final String id;
  final String projectId;
  final String name;
  final String goal;
  final String startDate;
  final String endDate;
  final SprintState state;
  final String? createdAt;
  final String? startedAt;
  final String? completedAt;

  const Sprint({
    required this.id,
    required this.projectId,
    required this.name,
    required this.goal,
    required this.startDate,
    required this.endDate,
    required this.state,
    this.createdAt,
    this.startedAt,
    this.completedAt,
  });

  Sprint copyWith({
    String? id,
    String? projectId,
    String? name,
    String? goal,
    String? startDate,
    String? endDate,
    SprintState? state,
    String? createdAt,
    String? startedAt,
    bool clearStartedAt = false,
    String? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Sprint(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      goal: goal ?? this.goal,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  static String? _cleanTimestamp(dynamic raw) {
    final s = (raw as String?)?.trim();
    return (s != null && s.isNotEmpty) ? s : null;
  }

  factory Sprint.fromJson(Map<String, dynamic> json) {
    return Sprint(
      id: json['id'] as String? ?? '',
      projectId: json['projectId'] as String? ?? '',
      name: json['name'] as String? ?? 'Sprint',
      goal: json['goal'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      state: SprintState.fromString(json['state'] as String?),
      createdAt: _cleanTimestamp(json['createdAt']),
      startedAt: _cleanTimestamp(json['startedAt']),
      completedAt: _cleanTimestamp(json['completedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'name': name,
      'goal': goal,
      'startDate': startDate,
      'endDate': endDate,
      'state': state.jsonValue,
      'createdAt': createdAt,
      'startedAt': startedAt,
      'completedAt': completedAt,
    };
  }
}
