import '../constants/workspace_constants.dart';
import 'enums.dart';

class WorkspaceSettings {
  final String storagePath;
  final String defaultPrefix;
  final bool compactDensity;
  final Map<IssueType, bool> enabledTiers;

  const WorkspaceSettings({
    required this.storagePath,
    this.defaultPrefix = WorkspaceConstants.defaultProjectPrefix,
    this.compactDensity = false,
    required this.enabledTiers,
  });

  factory WorkspaceSettings.defaults(String storagePath) {
    return WorkspaceSettings(
      storagePath: storagePath,
      defaultPrefix: WorkspaceConstants.defaultProjectPrefix,
      compactDensity: false,
      enabledTiers: const {
        IssueType.epic: true,
        IssueType.story: true,
        IssueType.task: true,
        IssueType.subTask: true,
      },
    );
  }

  bool isTierEnabled(IssueType type) => enabledTiers[type] ?? true;

  WorkspaceSettings copyWith({
    String? storagePath,
    String? defaultPrefix,
    bool? compactDensity,
    Map<IssueType, bool>? enabledTiers,
  }) {
    return WorkspaceSettings(
      storagePath: storagePath ?? this.storagePath,
      defaultPrefix: defaultPrefix ?? this.defaultPrefix,
      compactDensity: compactDensity ?? this.compactDensity,
      enabledTiers: enabledTiers ?? this.enabledTiers,
    );
  }

  factory WorkspaceSettings.fromJson(
    Map<String, dynamic> json, {
    required String fallbackStoragePath,
  }) {
    final rawTiers = json['enabledTiers'] as Map<String, dynamic>? ?? {};
    final tiers = <IssueType, bool>{
      for (final tier in IssueType.values)
        tier: rawTiers[tier.label] as bool? ?? true,
    };

    return WorkspaceSettings(
      storagePath: (json['storagePath'] as String?)?.isNotEmpty == true
          ? json['storagePath'] as String
          : fallbackStoragePath,
      defaultPrefix:
          json['defaultPrefix'] as String? ??
          WorkspaceConstants.defaultProjectPrefix,
      compactDensity: json['compactDensity'] as bool? ?? false,
      enabledTiers: tiers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storagePath': storagePath,
      'defaultPrefix': defaultPrefix,
      'compactDensity': compactDensity,
      'enabledTiers': {
        for (final entry in enabledTiers.entries) entry.key.label: entry.value,
      },
    };
  }
}
