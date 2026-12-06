import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/workspace_provider.dart';
import '../../shared/responsive.dart';
import '../../shared/widgets/tier_badge.dart';
import '../../shared/widgets/uniform_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _pathController;

  @override
  void initState() {
    super.initState();
    _pathController = TextEditingController(
      text: ref.read(settingsProvider).storagePath,
    );
  }

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  Future<void> _pickDirectory() async {
    final picked = await FilePicker.getDirectoryPath(
      dialogTitle: 'Select Local Workspace Storage Directory',
      initialDirectory: _pathController.text.trim().isNotEmpty
          ? _pathController.text.trim()
          : null,
    );
    if (picked != null && picked.trim().isNotEmpty) {
      _pathController.text = picked.trim();
      await _saveAndReloadPath();
    }
  }

  Future<void> _saveAndReloadPath() async {
    final nextPath = _pathController.text.trim();
    if (nextPath.isEmpty) return;

    await ref.read(settingsProvider.notifier).updateStoragePath(nextPath);
    await ref.read(workspaceProvider.notifier).reloadFromDisk(nextPath);
    if (mounted) {
      ref
          .read(navigationProvider.notifier)
          .showToast('Workspace storage updated & reloaded');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final settings = ref.watch(settingsProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = ref.watch(isDarkModeProvider);
    final isMobile = Responsive.isMobile(context);

    final String themeDescription = switch (themeMode) {
      ThemeMode.system =>
        'Following system appearance (${isDark ? 'Dark' : 'Light'}).',
      ThemeMode.light => 'Light theme active.',
      ThemeMode.dark => 'Dark theme active.',
    };

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.maxSettingsWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Workspace Settings',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Configure local storage path, appearance preferences, density, and issue hierarchy.',
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Appearance / Theme Mode (Follow System, Light, Dark)
              UniformCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APPEARANCE',
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Theme Mode',
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      themeDescription,
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusMedium,
                        ),
                        border: Border.all(color: colors.uniformBorder),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ThemeOptionButton(
                              label: 'Follow System',
                              icon: Icons.brightness_auto_outlined,
                              selected: themeMode == ThemeMode.system,
                              onTap: () => ref
                                  .read(themeProvider.notifier)
                                  .setThemeMode(ThemeMode.system),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _ThemeOptionButton(
                              label: 'Light',
                              icon: Icons.wb_sunny_outlined,
                              selected: themeMode == ThemeMode.light,
                              onTap: () => ref
                                  .read(themeProvider.notifier)
                                  .setThemeMode(ThemeMode.light),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _ThemeOptionButton(
                              label: 'Dark',
                              icon: Icons.dark_mode_outlined,
                              selected: themeMode == ThemeMode.dark,
                              onTap: () => ref
                                  .read(themeProvider.notifier)
                                  .setThemeMode(ThemeMode.dark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Local Storage Folder
              UniformCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOCAL DATA DIRECTORY',
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sync-Ready JSON Storage Path',
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Each project is stored atomically as a standalone JSON file for Syncthing, iCloud, or Dropbox.',
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (isMobile) ...[
                      TextField(
                        controller: _pathController,
                        style: context.typography.monoMedium,
                        decoration: const InputDecoration(
                          hintText: '/path/to/thittam_workspace',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickDirectory,
                              icon: const Icon(
                                Icons.folder_open_outlined,
                                size: 15,
                              ),
                              label: const Text('Browse'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveAndReloadPath,
                              child: const Text('Save & Reload'),
                            ),
                          ),
                        ],
                      ),
                    ] else
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _pathController,
                              style: context.typography.monoMedium,
                              decoration: const InputDecoration(
                                hintText: '/path/to/thittam_workspace',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _pickDirectory,
                            icon: const Icon(
                              Icons.folder_open_outlined,
                              size: 15,
                            ),
                            label: const Text('Browse'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saveAndReloadPath,
                            child: const Text('Save & Reload'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Density & Hierarchy Tiers
              UniformCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BOARD & HIERARCHY',
                      style: TextStyle(
                        fontSize: AppSizes.fontMicro,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Compact Card Density',
                                style: TextStyle(
                                  fontSize: AppSizes.fontSmall,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Reduces vertical spacing on Board cards for higher issue visibility.',
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Checkbox(
                          value: settings.compactDensity,
                          onChanged: (v) {
                            if (v != null) {
                              ref
                                  .read(settingsProvider.notifier)
                                  .toggleCompactDensity(v);
                            }
                          },
                        ),
                      ],
                    ),
                    Divider(height: 24, color: colors.uniformBorder),
                    Text(
                      'Visible Hierarchy Tiers',
                      style: TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Toggle which issue types appear in boards, backlogs, tree views, and calendars.',
                      style: TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final tier in IssueType.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            TierBadge(type: tier),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tier.label,
                                style: TextStyle(
                                  fontSize: AppSizes.fontXSmall,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Checkbox(
                              value: settings.isTierEnabled(tier),
                              onChanged: (v) {
                                if (v != null) {
                                  ref
                                      .read(settingsProvider.notifier)
                                      .toggleHierarchyTier(tier, v);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? AppColors.onPrimary : colors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppSizes.fontXSmall,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.onPrimary : colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
