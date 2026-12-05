import 'enums.dart';

class Sprint {
  final String id;
  final String projectId;
  final String name;
  final String goal;
  final String startDate;
  final String endDate;
  final SprintState state;

  const Sprint({
    required this.id,
    required this.projectId,
    required this.name,
    required this.goal,
    required this.startDate,
    required this.endDate,
    required this.state,
  });

  Sprint copyWith({
    String? id,
    String? projectId,
    String? name,
    String? goal,
    String? startDate,
    String? endDate,
    SprintState? state,
  }) {
    return Sprint(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      goal: goal ?? this.goal,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      state: state ?? this.state,
    );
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
    };
  }
}
