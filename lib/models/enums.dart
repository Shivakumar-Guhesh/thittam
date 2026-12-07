enum IssueType {
  epic('EPIC'),
  story('STORY');

  const IssueType(this.label);
  final String label;

  bool get isEpic => this == IssueType.epic;
  bool get isStory => this == IssueType.story;

  IssueType? get childType => this == IssueType.epic ? IssueType.story : null;

  static IssueType fromString(String? raw) {
    final normalized = (raw ?? 'STORY').trim().toUpperCase();
    if (normalized == 'EPIC') return IssueType.epic;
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
    return IssueStatus.backlog;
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
