import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_routes.dart';
import '../repositories/seed_data_repository.dart';
import '../schemas/llm_import_schema.dart';
import 'navigation_provider.dart';
import 'workspace_provider.dart';

class ImporterState {
  final String draftJson;
  final String? targetProjectId;
  final ImportValidationResult? previewResult;

  const ImporterState({
    required this.draftJson,
    this.targetProjectId,
    this.previewResult,
  });

  ImporterState copyWith({
    String? draftJson,
    String? targetProjectId,
    ImportValidationResult? previewResult,
    bool clearPreview = false,
  }) {
    return ImporterState(
      draftJson: draftJson ?? this.draftJson,
      targetProjectId: targetProjectId ?? this.targetProjectId,
      previewResult: clearPreview
          ? null
          : (previewResult ?? this.previewResult),
    );
  }
}

class ImporterNotifier extends Notifier<ImporterState> {
  @override
  ImporterState build() {
    return ImporterState(
      draftJson: SeedDataRepository.sampleLlmPayload,
      targetProjectId: ref.read(navigationProvider).activeProjectId,
    );
  }

  void setDraftJson(String text) {
    state = state.copyWith(draftJson: text);
  }

  void setTargetProject(String projectId) {
    state = state.copyWith(targetProjectId: projectId, clearPreview: true);
  }

  void loadSamplePlan() {
    state = state.copyWith(
      draftJson: SeedDataRepository.sampleLlmPayload,
      clearPreview: true,
    );
  }

  void clear() {
    state = state.copyWith(draftJson: '', clearPreview: true);
  }

  void validatePayload() {
    final workspace = ref.read(workspaceProvider);
    final nav = ref.read(navigationProvider);
    final projId = state.targetProjectId ?? nav.activeProjectId;
    final targetProject = workspace.projectById(projId);
    if (targetProject == null) return;

    final result = LlmImportSchema.validateAndMap(
      rawJson: state.draftJson,
      targetProject: targetProject,
      existingItems: workspace.items,
    );
    state = state.copyWith(previewResult: result);
  }

  void commitImport() {
    final preview = state.previewResult;
    if (preview == null || !preview.isValid) return;

    final entities = preview.mappedItems.map((m) => m.toWorkItem()).toList();
    ref
        .read(workspaceProvider.notifier)
        .importMappedItems(preview.targetProjectId, entities);

    final count = entities.length;
    state = state.copyWith(clearPreview: true);
    ref
        .read(navigationProvider.notifier)
        .showToast('Imported $count entities into workspace');
    ref
        .read(navigationProvider.notifier)
        .navigate(
          WorkspaceRoute.project,
          projectId: preview.targetProjectId,
          subTab: ProjectTab.backlog,
        );
  }
}

final importerProvider = NotifierProvider<ImporterNotifier, ImporterState>(
  ImporterNotifier.new,
);
