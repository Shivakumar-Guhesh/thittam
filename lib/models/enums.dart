enum IssueType {
  epic('EPIC'),
  story('STORY'),
  task('TASK'),
  subTask('SUB-TASK');

  const IssueType(this.label);
  final String label;

  IssueType get suggestedChildType {
    switch (this) {
      case IssueType.epic:
        return IssueType.story;
      case IssueType.story:
        return IssueType.task;
      case IssueType.task:
      case IssueType.subTask:
        return IssueType.subTask;
    }
  }

  static IssueType fromString(String? raw) {
    final normalized = (raw ?? 'STORY').trim().toUpperCase();
    if (normalized == 'FEATURE') return IssueType.task;
    for (final value in IssueType.values) {
      if (value.label == normalized || value.name.toUpperCase() == normalized) {
        return value;
      }
    }
    return IssueType.story;
  }
}

enum IssueStatus {
  backlog('Backlog'),
  todo('To Do'),
  inProgress('In Progress'),
  review('Review'),
  done('Done');

  const IssueStatus(this.label);
  final String label;

  static IssueStatus fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in IssueStatus.values) {
      if (value.label.toLowerCase() == normalized ||
          value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return IssueStatus.todo;
  }
}

enum IssuePriority {
  highest('Highest', '↑↑'),
  high('High', '↑'),
  medium('Medium', '='),
  low('Low', '↓'),
  lowest('Lowest', '↓↓');

  const IssuePriority(this.label, this.arrowSymbol);
  final String label;
  final String arrowSymbol;

  static IssuePriority fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in IssuePriority.values) {
      if (value.label.toLowerCase() == normalized) {
        return value;
      }
    }
    return IssuePriority.medium;
  }
}

enum ProjectMode {
  scrum('scrum', 'Scrum'),
  kanban('kanban', 'Kanban');

  const ProjectMode(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static ProjectMode fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized == 'kanban') return ProjectMode.kanban;
    return ProjectMode.scrum;
  }
}

enum SprintState {
  active('active'),
  future('future'),
  closed('closed');

  const SprintState(this.jsonValue);
  final String jsonValue;

  static SprintState fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in SprintState.values) {
      if (value.jsonValue == normalized) return value;
    }
    return SprintState.future;
  }
}

enum BoardGroupBy {
  none('None'),
  epic('Group by Epic');

  const BoardGroupBy(this.label);
  final String label;
}
