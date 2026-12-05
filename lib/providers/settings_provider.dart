import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';
import '../models/workspace_settings.dart';
import 'repository_provider.dart';

final initialSettingsProvider = Provider<WorkspaceSettings>((ref) {
  return WorkspaceSettings.defaults('');
});

class SettingsNotifier extends Notifier<WorkspaceSettings> {
  @override
  WorkspaceSettings build() {
    return ref.watch(initialSettingsProvider);
  }

  Future<void> updateStoragePath(String newPath) async {
    final trimmed = newPath.trim();
    if (trimmed.isEmpty) return;

    final updated = state.copyWith(storagePath: trimmed);
    state = updated;
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
  }

  Future<void> toggleCompactDensity(bool enabled) async {
    final updated = state.copyWith(compactDensity: enabled);
    state = updated;
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
  }

  Future<void> toggleHierarchyTier(IssueType tier, bool enabled) async {
    final nextTiers = Map<IssueType, bool>.from(state.enabledTiers)
      ..[tier] = enabled;
    final updated = state.copyWith(enabledTiers: nextTiers);
    state = updated;
    await ref.read(settingsRepositoryProvider).saveSettings(updated);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, WorkspaceSettings>(
  SettingsNotifier.new,
);
