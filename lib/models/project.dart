import 'package:flutter/material.dart';

import '../constants/workspace_constants.dart';

class Project {
  final String id;
  final String name;
  final String description;
  final String milestone;
  final String? createdAt;
  final String? updatedAt;
  final String? closedAt;

  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.milestone,
    this.createdAt,
    this.updatedAt,
    this.closedAt,
  });

  bool get isClosed => closedAt != null && closedAt!.isNotEmpty;

  ProjectColorSpec get colorSpec =>
      WorkspaceConstants.projectColorForSeed(id.isNotEmpty ? id : name);
  Color get color => colorSpec.accent;
  Color get onColor => colorSpec.onAccent;

  Project copyWith({
    String? id,
    String? name,
    String? description,
    String? milestone,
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
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      closedAt: clearClosedAt ? null : (closedAt ?? this.closedAt),
    );
  }

  static String? _cleanTimestamp(dynamic raw) {
    final s = (raw as String?)?.trim();
    return (s != null && s.isNotEmpty) ? s : null;
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Untitled Project',
      description: json['description'] as String? ?? '',
      milestone: json['milestone'] as String? ?? 'v1.0',
      createdAt: _cleanTimestamp(json['createdAt']),
      updatedAt: _cleanTimestamp(json['updatedAt']),
      closedAt: _cleanTimestamp(json['closedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'milestone': milestone,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'closedAt': closedAt,
    };
  }
}
