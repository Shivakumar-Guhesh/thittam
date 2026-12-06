import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/importer_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../schemas/llm_import_schema.dart';
import '../../shared/responsive.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/issue_type_icon.dart';
import '../../shared/widgets/priority_badge.dart';
import '../../shared/widgets/status_pill.dart';
import '../../shared/widgets/tier_badge.dart';
import '../../shared/widgets/uniform_card.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class ImporterScreen extends ConsumerStatefulWidget {
  const ImporterScreen({super.key});

  @override
  ConsumerState<ImporterScreen> createState() => _ImporterScreenState();
}

class _ImporterScreenState extends ConsumerState<ImporterScreen> {
  late final TextEditingController _jsonController;
  bool _showSchema = false;

  @override
  void initState() {
    super.initState();
    _jsonController = TextEditingController(
      text: ref.read(importerProvider).draftJson,
    );
  }

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  Future<void> _copyToClipboard(String content, String toastMessage) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (mounted) {
      ref.read(navigationProvider.notifier).showToast(toastMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final workspace = ref.watch(workspaceProvider);
    final importer = ref.watch(importerProvider);
    final isMobile = Responsive.isMobile(context);

    ref.listen<String>(importerProvider.select((s) => s.draftJson), (_, next) {
      if (_jsonController.text != next) {
        _jsonController.text = next;
      }
    });

    final selectedProjId =
        workspace.projects.any((p) => p.id == importer.targetProjectId)
        ? importer.targetProjectId!
        : (workspace.projects.isNotEmpty ? workspace.projects.first.id : '');

    final schemaCard = UniformCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LLM OUTPUT JSON SCHEMA',
                    style: TextStyle(
                      fontSize: AppSizes.fontMicro,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Copy this schema or prompt template into your LLM so its Epic → Story JSON output maps cleanly on import.',
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _showSchema = !_showSchema),
                    icon: Icon(
                      _showSchema
                          ? Icons.expand_less_rounded
                          : Icons.code_rounded,
                      size: 15,
                    ),
                    label: Text(_showSchema ? 'Hide Schema' : 'View Schema'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _copyToClipboard(
                      LlmImportSchema.prettyJsonSchema,
                      'Copied JSON Schema to clipboard',
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    label: const Text('Copy Schema'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _copyToClipboard(
                      LlmImportSchema.buildLlmPrompt(),
                      'Copied LLM prompt + JSON Schema',
                    ),
                    icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                    label: const Text('Copy LLM Prompt'),
                  ),
                ],
              ),
            ],
          ),
          if (_showSchema) ...[
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxHeight: 280),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.elevated,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                border: Border.all(color: colors.uniformBorder),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  LlmImportSchema.prettyJsonSchema,
                  style: context.typography.monoSmall.copyWith(
                    color: colors.textPrimary,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final editorCard = UniformCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'JSON PAYLOAD INPUT',
            style: TextStyle(
              fontSize: AppSizes.fontMicro,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (workspace.projects.isNotEmpty)
            Row(
              children: [
                Text(
                  'Target Project:',
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppDropdown<String>(
                    expanded: true,
                    value: selectedProjId,
                    options: workspace.projects
                        .map(
                          (p) => AppDropdownOption(
                            value: p.id,
                            label: p.name,
                            leading: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: p.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        ref.read(importerProvider.notifier).setTargetProject(v),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _jsonController,
            maxLines: 14,
            onChanged: (text) =>
                ref.read(importerProvider.notifier).setDraftJson(text),
            style: context.typography.monoSmall.copyWith(
              color: colors.textPrimary,
              height: 1.45,
            ),
            decoration: const InputDecoration(
              hintText: 'Paste JSON matching the ThittamWorkPlanImport schema...\n{\n  "plan_title": "...",\n  "items": [\n    { "temp_id": "epic_1", "type": "EPIC", "title": "..." },\n    { "temp_id": "story_1", "type": "STORY", "parent_temp_id": "epic_1", "title": "...", "acceptance_criteria": ["..."] }\n  ]\n}',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: () => ref.read(importerProvider.notifier).clear(),
                child: const Text('Clear'),
              ),
              ElevatedButton(
                onPressed: workspace.projects.isEmpty
                    ? null
                    : () =>
                          ref.read(importerProvider.notifier).validatePayload(),
                child: const Text('Validate & Preview'),
              ),
            ],
          ),
        ],
      ),
    );

    final preview = importer.previewResult;
    final previewCard = UniformCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'VALIDATION & MAPPED ENTITIES',
                style: TextStyle(
                  fontSize: AppSizes.fontMicro,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: colors.textMuted,
                ),
              ),
              if (preview != null && preview.isValid)
                ElevatedButton(
                  onPressed: () =>
                      ref.read(importerProvider.notifier).commitImport(),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text('Import ${preview.mappedItems.length} Items'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (preview == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'Copy the JSON Schema above for your LLM, paste its JSON output here, and click "Validate & Preview".',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    color: colors.textMuted,
                  ),
                ),
              ),
            )
          else if (!preview.isValid)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                border: Border.all(color: Theme.of(context).colorScheme.error),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Validation Error',
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    preview.error ?? 'Payload did not yield any valid items.',
                    style: TextStyle(
                      fontSize: AppSizes.fontXXSmall,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.semanticColors.successContainer,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                border: Border.all(color: context.semanticColors.success),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: context.semanticColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Plan "${preview.planTitle ?? 'Imported Plan'}" valid — ${preview.mappedItems.length} entities ready.',
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        fontWeight: FontWeight.w600,
                        color: context.semanticColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (preview.warnings.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  border: Border.all(color: colors.uniformBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Warnings (${preview.warnings.length})',
                      style: TextStyle(
                        fontSize: AppSizes.fontXXSmall,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final warn in preview.warnings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '• $warn',
                          style: TextStyle(
                            fontSize: AppSizes.fontXXSmall,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            for (final item in preview.mappedItems)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.elevated,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  border: Border.all(color: colors.uniformBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IssueTypeIcon(type: item.type, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          item.permanentId,
                          style: context.typography.monoSmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        TierBadge(type: item.type),
                        const Spacer(),
                        PriorityBadge(priority: item.priority),
                        const SizedBox(width: 6),
                        StatusPill(status: item.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (item.parentPermanentId != null ||
                        item.acceptanceCriteria.isNotEmpty ||
                        item.dependsOn.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (item.parentPermanentId != null)
                            Text(
                              '↳ Epic: ${item.parentPermanentId}',
                              style: context.typography.monoMicro.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          if (item.acceptanceCriteria.isNotEmpty)
                            Text(
                              '• ${item.acceptanceCriteria.length} AC',
                              style: context.typography.monoMicro.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          if (item.dependsOn.isNotEmpty)
                            Text(
                              '• Depends on: ${item.dependsOn.join(', ')}',
                              style: context.typography.monoMicro.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.maxImporterWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'External LLM Payload Importer',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Validate and import structured Project → Epic → Story JSON hierarchies generated by any external LLM.',
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              schemaCard,
              const SizedBox(height: 16),
              if (Responsive.isDesktop(context))
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: editorCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: previewCard),
                  ],
                )
              else ...[
                editorCard,
                const SizedBox(height: 16),
                previewCard,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
