import 'package:flutter/material.dart';

import '../../theme/app_animations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';

class ToastBanner extends StatelessWidget {
  final String? message;
  final VoidCallback? onUndo;
  final VoidCallback? onDismiss;

  const ToastBanner({
    super.key,
    required this.message,
    this.onUndo,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final msg = message;
    if (msg == null || msg.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = context.thittamColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedOpacity(
      opacity: 1.0,
      duration: AppAnimations.durationFast,
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
            border: Border.all(color: colors.uniformBorderHover),
            boxShadow: const [
              BoxShadow(
                color: Color(0x38000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.primary : AppColors.statusTodo,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  msg,
                  style: TextStyle(
                    fontSize: AppSizes.fontXSmall,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (onUndo != null) ...[
                const SizedBox(width: 12),
                InkWell(
                  onTap: onUndo,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    ),
                    child: const Text(
                      'Undo',
                      style: TextStyle(
                        fontSize: AppSizes.fontXXSmall,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
              if (onDismiss != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: onDismiss,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
