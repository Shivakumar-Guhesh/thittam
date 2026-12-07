import 'package:flutter/material.dart';

import '../constants/workspace_constants.dart';

class Project {
  final String id;
  final String name;
  final String description;
  final String milestone;
  final String? problemStatement;
  final String? scope;
  final List<String> techStack;
  final String? targetAudience;
  final String? architectureNotes;
  final String? repositoryUrl;
  final List<String> references;
  final String? createdAt;
  final String? updatedAt;
  final String? closedAt;

  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.milestone,
    this.problemStatement,
    this.scope,
    this.techStack = const [],
    this.targetAudience,
    this.architectureNotes,
    this.repositoryUrl,
    this.references = const [],
    this.createdAt,
    this.updatedAt,
    this.closedAt,
  });

  bool get isClosed => closedAt != null && closedAt!.isNotEmpty;

  bool get hasExtendedDetails =>
      (problemStatement != null && problemStatement!.isNotEmpty) ||
      (scope != null && scope!.isNotEmpty) ||
      techStack.isNotEmpty ||
      (targetAudience != null && targetAudience!.isNotEmpty) ||
      (architectureNotes != null && architectureNotes!.isNotEmpty) ||
      (repositoryUrl != null && repositoryUrl!.isNotEmpty) ||
      references.isNotEmpty;

  ProjectColorSpec get colorSpec =>
      WorkspaceConstants.projectColorForSeed(id.isNotEmpty ? id : name);
  Color get color => colorSpec.accent;
  Color get onColor => colorSpec.onAccent;

  Project copyWith({
    String? id,
    String? name,
    String? description,
    String? milestone,
    String? problemStatement,
    bool clearProblemStatement = false,
    String? scope,
    bool clearScope = false,
    List<String>? techStack,
    String? targetAudience,
    bool clearTargetAudience = false,
    String? architectureNotes,
    bool clearArchitectureNotes = false,
    String? repositoryUrl,
    bool clearRepositoryUrl = false,
    List<String>? references,
    String? createdAt,
    String? updatedAt,
    String? closedAt,
    bool clearClosedAt = false,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      milestone: milestone ?? this.milestone,
      problemStatement: clearProblemStatement
          ? null
          : (problemStatement ?? this.problemStatement),
      scope: clearScope ? null : (scope ?? this.scope),
      techStack: techStack ?? this.techStack,
      targetAudience: clearTargetAudience
          ? null
          : (targetAudience ?? this.targetAudience),
      architectureNotes: clearArchitectureNotes
          ? null
          : (architectureNotes ?? this.architectureNotes),
      repositoryUrl: clearRepositoryUrl
          ? null
          : (repositoryUrl ?? this.repositoryUrl),
      references: references ?? this.references,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Untitled Project',
      description: json['description'] as String? ?? '',
      milestone: json['milestone'] as String? ?? 'v1.0',
      problemStatement: _cleanString(
        json['problemStatement'] ?? json['problem_statement'],
      ),
      scope: _cleanString(json['scope']),
      techStack: _parseStringList(json['techStack'] ?? json['tech_stack']),
      targetAudience: _cleanString(
        json['targetAudience'] ?? json['target_audience'],
      ),
      architectureNotes: _cleanString(
        json['architectureNotes'] ?? json['architecture_notes'],
      ),
      repositoryUrl: _cleanString(
        json['repositoryUrl'] ?? json['repository_url'],
      ),
      references: _parseStringList(json['references']),
      createdAt: _cleanString(json['createdAt']),
      updatedAt: _cleanString(json['updatedAt']),
      closedAt: _cleanString(json['closedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'milestone': milestone,
      if (problemStatement != null) 'problemStatement': problemStatement,
      if (scope != null) 'scope': scope,
      if (techStack.isNotEmpty) 'techStack': techStack,
      if (targetAudience != null) 'targetAudience': targetAudience,
      if (architectureNotes != null) 'architectureNotes': architectureNotes,
      if (repositoryUrl != null) 'repositoryUrl': repositoryUrl,
      if (references.isNotEmpty) 'references': references,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'closedAt': closedAt,
    };
  }
}
