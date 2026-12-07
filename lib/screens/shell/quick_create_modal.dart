import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_routes.dart';
import '../../models/enums.dart';
import '../../models/work_item.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/widgets/app_dropdown.dart';
import '../../shared/widgets/issue_type_icon.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class QuickCreateModal extends ConsumerStatefulWidget {
  final String? presetProjectId;
  final String? presetParentId;
  final IssueType? presetType;
  final bool startOnProjectTab;
  final String? presetSprintId;

  const QuickCreateModal({
    super.key,
    this.presetProjectId,
    this.presetParentId,
    this.presetType,
    this.startOnProjectTab = false,
    this.presetSprintId,
  });

  static Future<void> show(
    BuildContext context, {
    String? presetProjectId,
    String? presetParentId,
    IssueType? presetType,
    bool startOnProjectTab = false,
    String? presetSprintId,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: AppColors.modalBackdrop,
      builder: (_) => QuickCreateModal(
        presetProjectId: presetProjectId,
        presetParentId: presetParentId,
        presetType: presetType,
        startOnProjectTab: startOnProjectTab,
        presetSprintId: presetSprintId,
      ),
    );
  }

  @override
  ConsumerState<QuickCreateModal> createState() => _QuickCreateModalState();
}

class _QuickCreateModalState extends ConsumerState<QuickCreateModal> {
  late bool _isProjectTab;
  bool _showOptionalProjectFields = false;

  // Work Item Form State
  final _itemFormKey = GlobalKey<FormState>();
  late String _selectedProjectId;
  late IssueType _selectedType;
  String? _selectedParentId;
  String? _selectedSprintId;
  IssueStatus _selectedStatus = IssueStatus.backlog;
  IssuePriority _selectedPriority = IssuePriority.medium;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _techNotesController = TextEditingController();
  final _pointsController = TextEditingController(text: '3');
  final _startDateController = TextEditingController();
  late final TextEditingController _dueDateController;
  final _acceptanceCriteriaController = TextEditingController();
  final _labelsController = TextEditingController();
  final _referencesController = TextEditingController();
  final List<String> _selectedDependsOn = [];

  // New Project Form State
  final _projectFormKey = GlobalKey<FormState>();
  final _projNameController = TextEditingController();
  late final TextEditingController _projMilestoneController;
  final _projDescController = TextEditingController();
  final _projProblemController = TextEditingController();
  final _projScopeController = TextEditingController();
  final _projTechStackController = TextEditingController();
  final _projAudienceController = TextEditingController();
  final _projArchController = TextEditingController();
  final _projRepoController = TextEditingController();
  final _projRefsController = TextEditingController();

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void initState() {
    super.initState();
    final workspace = ref.read(workspaceProvider);
    final nav = ref.read(navigationProvider);
    final now = DateTime.now();

    _dueDateController = TextEditingController(
      text: _formatDate(now.add(const Duration(days: 7))),
    );
    _projMilestoneController = TextEditingController(
      text: '${_formatDate(now.add(const Duration(days: 30)))} · v0.1',
    );

    _isProjectTab = widget.startOnProjectTab || workspace.projects.isEmpty;
    _selectedProjectId =
        widget.presetProjectId ??
        (workspace.projectById(nav.activeProjectId)?.id ??
            (workspace.projects.isNotEmpty ? workspace.projects.first.id : ''));
    _selectedType = widget.presetType ?? IssueType.story;
    _selectedParentId = _selectedType == IssueType.story
        ? widget.presetParentId
        : null;
    _selectedSprintId =
        (_selectedType == IssueType.story && widget.presetSprintId != 'BACKLOG')
        ? widget.presetSprintId
        : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _techNotesController.dispose();
    _pointsController.dispose();
    _startDateController.dispose();
    _dueDateController.dispose();
    _acceptanceCriteriaController.dispose();
    _labelsController.dispose();
    _referencesController.dispose();
    _projNameController.dispose();
    _projMilestoneController.dispose();
    _projDescController.dispose();
    _projProblemController.dispose();
    _projScopeController.dispose();
    _projTechStackController.dispose();
    _projAudienceController.dispose();
    _projArchController.dispose();
    _projRepoController.dispose();
    _projRefsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final parsed = DateTime.tryParse(controller.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: parsed,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => controller.text = _formatDate(picked));
    }
  }

  List<String> _parseCommaSeparated(String raw) {
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  void _submitWorkItem() {
    if (_selectedProjectId.isEmpty) return;
    if (!(_itemFormKey.currentState?.validate() ?? false)) return;

    final isStory = _selectedType == IssueType.story;
    final labels = _parseCommaSeparated(_labelsController.text);
    final references = _parseCommaSeparated(_referencesController.text);
    final criteria = isStory
        ? _acceptanceCriteriaController.text
              .split('\n')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .map((e) => AcceptanceCriterion(text: e))
              .toList()
        : const <AcceptanceCriterion>[];

    final startDateText = _startDateController.text.trim();
    final dueDateText = _dueDateController.text.trim();

    final created = ref
        .read(workspaceProvider.notifier)
        .createWorkItem(
          projectId: _selectedProjectId,
          sprintId: isStory ? _selectedSprintId : null,
          type: _selectedType,
          parentId: isStory ? _selectedParentId : null,
          title: _titleController.text,
          description: _descController.text,
          technicalNotes: _techNotesController.text.trim(),
          status: _selectedStatus,
          priority: _selectedPriority,
          points: isStory ? (int.tryParse(_pointsController.text) ?? 0) : 0,
          startDate: startDateText.isEmpty ? null : startDateText,
          dueDate: dueDateText.isEmpty ? null : dueDateText,
          labels: labels,
          acceptanceCriteria: criteria,
          dependsOn: isStory ? List<String>.from(_selectedDependsOn) : const [],
          references: references,
        );

    Navigator.of(context).pop();
    ref
        .read(navigationProvider.notifier)
        .showToast('Created ${created.id}', undoable: true);
  }

  void _submitNewProject() {
    if (!(_projectFormKey.currentState?.validate() ?? false)) return;

    final created = ref
        .read(workspaceProvider.notifier)
        .createProject(
          name: _projNameController.text,
          milestone: _projMilestoneController.text,
          description: _projDescController.text,
          problemStatement: _projProblemController.text,
          scope: _projScopeController.text,
          techStack: _parseCommaSeparated(_projTechStackController.text),
          targetAudience: _projAudienceController.text,
          architectureNotes: _projArchController.text,
          repositoryUrl: _projRepoController.text,
          references: _parseCommaSeparated(_projRefsController.text),
        );

    Navigator.of(context).pop();
    final nav = ref.read(navigationProvider.notifier);
    nav.showToast('Created project ${created.name}', undoable: true);
    if (ref.read(navigationProvider).currentView != WorkspaceRoute.dashboard) {
      nav.navigate(WorkspaceRoute.project, projectId: created.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.spaceMedium),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.quickCreateModalMaxWidth,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceMedium + 4,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.uniformBorder),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Quick Create',
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusMedium,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TabButton(
                            label: 'Work Item',
                            active: !_isProjectTab,
                            onTap: () => setState(() => _isProjectTab = false),
                          ),
                          _TabButton(
                            label: 'New Project',
                            active: _isProjectTab,
                            onTap: () => setState(() => _isProjectTab = true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.spaceMedium + 4),
                child: _isProjectTab
                    ? _buildProjectForm(context)
                    : _buildWorkItemForm(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkItemForm(BuildContext context) {
    final workspace = ref.watch(workspaceProvider);
    final colors = context.thittamColors;

    if (workspace.projects.isEmpty) {
      return Column(
        children: [
          Text(
            'Create a project first before adding work items.',
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => setState(() => _isProjectTab = true),
            child: const Text('Switch to New Project'),
          ),
        ],
      );
    }

    final effectiveProjId =
        workspace.projects.any((p) => p.id == _selectedProjectId)
        ? _selectedProjectId
        : workspace.projects.first.id;
    final epics = workspace.epicsForProject(effectiveProjId);
    final stories = workspace.storiesForProject(effectiveProjId);
    final openSprints = workspace.sprintsForProject(effectiveProjId);
    final isStory = _selectedType == IssueType.story;
    final availableDependencies = stories
        .where((s) => !_selectedDependsOn.contains(s.id))
        .toList();

    return Form(
      key: _itemFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _LabeledField(
                  label: 'PROJECT',
                  child: AppDropdown<String>(
                    expanded: true,
                    value: effectiveProjId,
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
                    onChanged: (val) {
                      setState(() {
                        _selectedProjectId = val;
                        _selectedParentId = null;
                        _selectedSprintId = null;
                        _selectedDependsOn.clear();
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabeledField(
                  label: 'ISSUE TYPE',
                  child: AppDropdown<IssueType>(
                    expanded: true,
                    value: _selectedType,
                    options: IssueType.values
                        .map(
                          (t) => AppDropdownOption(
                            value: t,
                            label: t.label,
                            leading: IssueTypeIcon(type: t, size: 12),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedType = val;
                        if (val == IssueType.epic) {
                          _selectedParentId = null;
                          _selectedSprintId = null;
                          _selectedDependsOn.clear();
                        }
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          if (isStory) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: 'PARENT EPIC',
                    child: AppDropdown<String?>(
                      expanded: true,
                      value: epics.any((e) => e.id == _selectedParentId)
                          ? _selectedParentId
                          : null,
                      options: [
                        const AppDropdownOption<String?>(
                          value: null,
                          label: 'None (Standalone Story)',
                        ),
                        ...epics.map(
                          (e) => AppDropdownOption<String?>(
                            value: e.id,
                            label: '${e.id} — ${e.title}',
                            leading: const IssueTypeIcon(
                              type: IssueType.epic,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedParentId = val),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LabeledField(
                    label: 'SPRINT ASSIGNMENT',
                    child: AppDropdown<String?>(
                      expanded: true,
                      value: openSprints.any((s) => s.id == _selectedSprintId)
                          ? _selectedSprintId
                          : null,
                      options: [
                        const AppDropdownOption<String?>(
                          value: null,
                          label: 'Backlog',
                        ),
                        ...openSprints.map(
                          (s) => AppDropdownOption<String?>(
                            value: s.id,
                            label: '${s.name} (${s.state.jsonValue})',
                          ),
                        ),
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedSprintId = val),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          _LabeledField(
            label: 'SUMMARY',
            child: TextFormField(
              controller: _titleController,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: isStory
                    ? 'e.g., Implement sprint velocity & burndown widget'
                    : 'e.g., Core Authentication & Session Management',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Summary is required'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: 'DESCRIPTION',
            child: TextFormField(
              controller: _descController,
              maxLines: 3,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: isStory
                    ? 'User outcome, scope, and context...'
                    : 'Epic goals, milestone scope, and deliverables...',
              ),
            ),
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: 'TECHNICAL NOTES',
            child: TextFormField(
              controller: _techNotesController,
              maxLines: 2,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Architecture hints, API contracts, edge cases...',
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LabeledField(
                  label: 'STATUS',
                  child: AppDropdown<IssueStatus>(
                    expanded: true,
                    value: _selectedStatus,
                    options: IssueStatus.values
                        .map((s) => AppDropdownOption(value: s, label: s.label))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedStatus = v),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LabeledField(
                  label: 'PRIORITY',
                  child: AppDropdown<IssuePriority>(
                    expanded: true,
                    value: _selectedPriority,
                    options: IssuePriority.values
                        .map((p) => AppDropdownOption(value: p, label: p.label))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedPriority = v),
                  ),
                ),
              ),
              if (isStory) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _LabeledField(
                    label: 'STORY POINTS',
                    child: TextFormField(
                      controller: _pointsController,
                      keyboardType: TextInputType.number,
                      style: context.typography.monoMedium,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LabeledField(
                  label: 'START DATE',
                  child: TextFormField(
                    controller: _startDateController,
                    readOnly: true,
                    onTap: () => _pickDate(_startDateController),
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Optional',
                      suffixIcon: _startDateController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 14),
                              onPressed: () =>
                                  setState(() => _startDateController.clear()),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LabeledField(
                  label: 'DUE DATE',
                  child: TextFormField(
                    controller: _dueDateController,
                    readOnly: true,
                    onTap: () => _pickDate(_dueDateController),
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: colors.textPrimary,
                    ),
                    decoration: const InputDecoration(hintText: 'YYYY-MM-DD'),
                  ),
                ),
              ),
            ],
          ),
          if (isStory) ...[
            const SizedBox(height: 14),
            _LabeledField(
              label: 'ACCEPTANCE CRITERIA (ONE PER LINE)',
              child: TextFormField(
                controller: _acceptanceCriteriaController,
                maxLines: 3,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Given a valid payload...\nThen the story appears in backlog...',
                ),
              ),
            ),
            if (stories.isNotEmpty) ...[
              const SizedBox(height: 14),
              _LabeledField(
                label: 'DEPENDS ON (STORIES)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (availableDependencies.isNotEmpty)
                      AppDropdown<String?>(
                        expanded: true,
                        value: null,
                        options: [
                          const AppDropdownOption<String?>(
                            value: null,
                            label: '+ Add blocker story...',
                          ),
                          ...availableDependencies.map(
                            (s) => AppDropdownOption<String?>(
                              value: s.id,
                              label: '${s.id} — ${s.title}',
                              leading: const IssueTypeIcon(
                                type: IssueType.story,
                                size: 12,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null &&
                              !_selectedDependsOn.contains(val)) {
                            setState(() => _selectedDependsOn.add(val));
                          }
                        },
                      ),
                    if (_selectedDependsOn.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _selectedDependsOn.map((depId) {
                          return Chip(
                            label: Text(
                              depId,
                              style: context.typography.monoMicro,
                            ),
                            onDeleted: () => setState(
                              () => _selectedDependsOn.remove(depId),
                            ),
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 14),
          _LabeledField(
            label: 'LABELS / TAGS (COMMA-SEPARATED)',
            child: TextFormField(
              controller: _labelsController,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'e.g., ui, sprint-engine, local-first',
              ),
            ),
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: 'REFERENCES (COMMA-SEPARATED)',
            child: TextFormField(
              controller: _referencesController,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'e.g., docs/spec.md, https://example.com/pr/12',
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.uniformBorder)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submitWorkItem,
                  child: Text(isStory ? 'Create Story' : 'Create Epic'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectForm(BuildContext context) {
    final colors = context.thittamColors;

    return Form(
      key: _projectFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LabeledField(
            label: 'PROJECT NAME',
            child: TextFormField(
              controller: _projNameController,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'e.g., Rust Query Engine',
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Project name is required'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: 'MILESTONE',
            child: TextFormField(
              controller: _projMilestoneController,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: const InputDecoration(hintText: '2027-01-15 · v0.1'),
            ),
          ),
          const SizedBox(height: 14),
          _LabeledField(
            label: 'DESCRIPTION',
            child: TextFormField(
              controller: _projDescController,
              maxLines: 3,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Short overview and key goals for this project...',
              ),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () => setState(
              () => _showOptionalProjectFields = !_showOptionalProjectFields,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: colors.elevated,
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                border: Border.all(color: colors.uniformBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    _showOptionalProjectFields
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.chevron_right_rounded,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Optional Project Brief (Problem Statement, Scope, Tech Stack...)',
                      style: TextStyle(
                        fontSize: AppSizes.fontXXSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showOptionalProjectFields) ...[
            const SizedBox(height: 14),
            _LabeledField(
              label: 'PROBLEM STATEMENT (OPTIONAL)',
              child: TextFormField(
                controller: _projProblemController,
                maxLines: 2,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'What problem are we solving and why?',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _LabeledField(
              label: 'SCOPE & DELIVERABLES (OPTIONAL)',
              child: TextFormField(
                controller: _projScopeController,
                maxLines: 2,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'In-scope boundaries, key milestones, non-goals...',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: 'TECH STACK (COMMA-SEPARATED)',
                    child: TextFormField(
                      controller: _projTechStackController,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g., Rust, Flutter, SQLite',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LabeledField(
                    label: 'TARGET AUDIENCE (OPTIONAL)',
                    child: TextFormField(
                      controller: _projAudienceController,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g., Data engineers',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _LabeledField(
              label: 'ARCHITECTURE NOTES (OPTIONAL)',
              child: TextFormField(
                controller: _projArchController,
                maxLines: 2,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'System design, storage model, key constraints...',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: 'REPOSITORY / DOCS URL (OPTIONAL)',
                    child: TextFormField(
                      controller: _projRepoController,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'https://github.com/...',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LabeledField(
                    label: 'REFERENCES (COMMA-SEPARATED)',
                    child: TextFormField(
                      controller: _projRefsController,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'docs/rfc.md, spec link',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.uniformBorder)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submitNewProject,
                  child: const Text('Create Project'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontXSmall,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? AppColors.onPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontMicro,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: colors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}
