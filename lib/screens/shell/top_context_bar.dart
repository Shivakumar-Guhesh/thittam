import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_routes.dart';
import '../../providers/filter_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';

class TopContextBar extends ConsumerStatefulWidget {
  final FocusNode searchFocusNode;

  const TopContextBar({super.key, required this.searchFocusNode});

  @override
  ConsumerState<TopContextBar> createState() => _TopContextBarState();
}

class _TopContextBarState extends ConsumerState<TopContextBar> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _undo() {
    final label = ref.read(workspaceProvider.notifier).undo();
    if (label != null) {
      ref.read(navigationProvider.notifier).showToast('Undid: $label');
    }
  }

  void _redo() {
    final label = ref.read(workspaceProvider.notifier).redo();
    if (label != null) {
      ref
          .read(navigationProvider.notifier)
          .showToast('Redid: $label', undoable: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final nav = ref.watch(navigationProvider);
    final workspace = ref.watch(workspaceProvider);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceLarge,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.uniformBorder,
            width: AppSizes.borderSmall,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(child: _buildBreadcrumbs(context, nav, workspace)),
          const SizedBox(width: 8),
          Tooltip(
            message: workspace.canUndo
                ? 'Undo: ${workspace.nextUndoLabel}'
                : 'Nothing to undo',
            child: InkWell(
              onTap: workspace.canUndo ? _undo : null,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              child: Opacity(
                opacity: workspace.canUndo ? 1.0 : 0.35,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    border: Border.all(color: colors.uniformBorder),
                  ),
                  child: Icon(
                    Icons.undo_rounded,
                    size: 16,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: workspace.canRedo
                ? 'Redo: ${workspace.nextRedoLabel}'
                : 'Nothing to redo',
            child: InkWell(
              onTap: workspace.canRedo ? _redo : null,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              child: Opacity(
                opacity: workspace.canRedo ? 1.0 : 0.35,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.elevated,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    border: Border.all(color: colors.uniformBorder),
                  ),
                  child: Icon(
                    Icons.redo_rounded,
                    size: 16,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 224,
            height: 34,
            child: TextField(
              controller: _searchController,
              focusNode: widget.searchFocusNode,
              onChanged: (value) =>
                  ref.read(filterProvider.notifier).setSearchQuery(value),
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Filter issues or IDs...',
                prefixIcon: Icon(
                  Icons.search,
                  size: 15,
                  color: colors.textMuted,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs(
    BuildContext context,
    NavigationState nav,
    WorkspaceState workspace,
  ) {
    final colors = context.thittamColors;

    Widget linkWorkspace() => InkWell(
      onTap: () => ref
          .read(navigationProvider.notifier)
          .navigate(WorkspaceRoute.dashboard),
      child: Text(
        'Workspace',
        style: TextStyle(
          fontSize: AppSizes.fontXSmall,
          color: colors.textSecondary,
        ),
      ),
    );

    final slash = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text('/', style: TextStyle(color: colors.textMuted)),
    );

    switch (nav.currentView) {
      case WorkspaceRoute.dashboard:
        return Row(
          children: [
            Text(
              'Global Dashboard',
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            slash,
            Flexible(
              child: Text(
                'Cross-Project Overview',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        );

      case WorkspaceRoute.calendar:
        return Row(
          children: [
            linkWorkspace(),
            slash,
            Text(
              'Global Calendar',
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        );

      case WorkspaceRoute.importer:
        return Row(
          children: [
            linkWorkspace(),
            slash,
            Flexible(
              child: Text(
                'External LLM Payload Importer',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        );

      case WorkspaceRoute.settings:
        return Row(
          children: [
            linkWorkspace(),
            slash,
            Text(
              'Settings',
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        );

      case WorkspaceRoute.project:
        final proj = workspace.projectById(nav.activeProjectId);
        if (proj == null) return linkWorkspace();
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            linkWorkspace(),
            slash,
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: proj.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              proj.name,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            slash,
            Text(
              nav.projectTab.label,
              style: TextStyle(
                fontSize: AppSizes.fontXSmall,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
          ],
        );
    }
  }
}
