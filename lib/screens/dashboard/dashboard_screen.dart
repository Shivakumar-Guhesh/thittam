import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/app_routes.dart';
import '../../providers/filter_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/responsive.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../shell/quick_create_modal.dart';
import 'widgets/kpi_cards_row.dart';
import 'widgets/projects_carousel.dart';
import 'widgets/upcoming_queue_list.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.thittamColors;
    final workspace = ref.watch(workspaceProvider);
    final query = ref.watch(filterProvider.select((f) => f.searchQuery));
    final isMobile = Responsive.isMobile(context);

    final filteredItems = query.isEmpty
        ? workspace.items
        : workspace.items
              .where(
                (i) =>
                    i.title.toLowerCase().contains(query) ||
                    i.id.toLowerCase().contains(query) ||
                    i.labels.any((l) => l.toLowerCase().contains(query)),
              )
              .toList();

    final activeProjectsCount = workspace.projects
        .where((p) => !p.isClosed)
        .length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.maxDashboardWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Workspace Overview',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Local cross-project overview, active sprints, and upcoming execution deadlines.',
                        style: TextStyle(
                          fontSize: AppSizes.fontXSmall,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => ref
                            .read(navigationProvider.notifier)
                            .navigate(WorkspaceRoute.importer),
                        icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                        label: const Text('Import LLM Plan'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () => QuickCreateModal.show(context),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('New Issue / Project'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              KpiCardsRow(
                activeProjectsCount: activeProjectsCount,
                filteredItems: filteredItems,
              ),
              const SizedBox(height: 24),
              ProjectsCarousel(
                projects: workspace.projects,
                allItems: workspace.items,
              ),
              const SizedBox(height: 24),
              UpcomingQueueList(filteredItems: filteredItems),
            ],
          ),
        ),
      ),
    );
  }
}
