import 'package:flutter/material.dart';

import '../constants/workspace_constants.dart';
import 'enums.dart';

class Project {
  final String id;
  final String key;
  final String name;
  final ProjectMode mode;
  final String colorHex;
  final String description;
  final String milestone;

  const Project({
    required this.id,
    required this.key,
    required this.name,
    required this.mode,
    required this.colorHex,
    required this.description,
    required this.milestone,
  });

  Color get color => WorkspaceConstants.hexToColor(colorHex);

  Project copyWith({
    String? id,
    String? key,
    String? name,
    ProjectMode? mode,
    String? colorHex,
    String? description,
    String? milestone,
  }) {
    return Project(
      id: id ?? this.id,
      key: key ?? this.key,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      colorHex: colorHex ?? this.colorHex,
      description: description ?? this.description,
      milestone: milestone ?? this.milestone,
    );
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String? ?? '',
      key: (json['key'] as String? ?? 'THM').toUpperCase(),
      name: json['name'] as String? ?? 'Untitled Project',
      mode: ProjectMode.fromString(json['mode'] as String?),
      colorHex: json['color'] as String? ?? '#6366F1',
      description: json['description'] as String? ?? '',
      milestone: json['milestone'] as String? ?? 'v1.0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'name': name,
      'mode': mode.jsonValue,
      'color': colorHex,
      'description': description,
      'milestone': milestone,
    };
  }
}
