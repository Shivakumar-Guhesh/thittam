import 'package:flutter/material.dart';

import '../../theme/app_animations.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';

class AppDropdownOption<T> {
  final T value;
  final String label;
  final Widget? leading;

  const AppDropdownOption({
    required this.value,
    required this.label,
    this.leading,
  });
}

class AppDropdown<T> extends StatefulWidget {
  final T value;
  final List<AppDropdownOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool compact;
  final bool expanded;
  final Color? backgroundColor;
  final TextStyle? textStyle;

  const AppDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.compact = false,
    this.expanded = false,
    this.backgroundColor,
    this.textStyle,
  });

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  bool _hovered = false;

  AppDropdownOption<T>? _selectedOption() {
    for (final opt in widget.options) {
      if (opt.value == widget.value) return opt;
    }
    return widget.options.isNotEmpty ? widget.options.first : null;
  }

  Future<void> _openMenu() async {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final topLeft = renderBox.localToGlobal(Offset.zero, ancestor: overlay);
    final bottomRight = renderBox.localToGlobal(
      renderBox.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );

    final colors = context.thittamColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checkColor = isDark ? AppColors.primary : colors.textPrimary;

    final selected = await showMenu<T>(
      context: context,
      color: colors.surface,
      elevation: AppSizes.elevationMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        side: BorderSide(color: colors.uniformBorder),
      ),
      position: RelativeRect.fromRect(
        Rect.fromPoints(topLeft, bottomRight),
        Offset.zero & overlay.size,
      ),
      constraints: BoxConstraints(
        minWidth: renderBox.size.width,
        maxWidth: 340,
      ),
      items: [
        for (final opt in widget.options)
          PopupMenuItem<T>(
            value: opt.value,
            height: 36,
            child: Row(
              children: [
                if (opt.leading != null) ...[
                  opt.leading!,
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    opt.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      fontWeight: opt.value == widget.value
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                if (opt.value == widget.value) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_rounded, size: 15, color: checkColor),
                ],
              ],
            ),
          ),
      ],
    );

    if (selected != null && selected != widget.value) {
      widget.onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final selected = _selectedOption();
    final height = widget.compact ? 28.0 : AppSizes.inputHeight;
    final bg = widget.backgroundColor ?? colors.elevated;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: _openMenu,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: AnimatedContainer(
          duration: AppAnimations.durationFast,
          height: height,
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 8 : 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            border: Border.all(
              color: _hovered
                  ? colors.uniformBorderHover
                  : colors.uniformBorder,
            ),
          ),
          child: Row(
            mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (selected?.leading != null) ...[
                selected!.leading!,
                const SizedBox(width: 6),
              ],
              if (widget.expanded)
                Expanded(
                  child: Text(
                    selected?.label ?? '',
                    overflow: TextOverflow.ellipsis,
                    style:
                        widget.textStyle ??
                        TextStyle(
                          fontSize: widget.compact
                              ? AppSizes.fontXXSmall
                              : AppSizes.fontXSmall,
                          color: colors.textPrimary,
                        ),
                  ),
                )
              else
                Flexible(
                  child: Text(
                    selected?.label ?? '',
                    overflow: TextOverflow.ellipsis,
                    style:
                        widget.textStyle ??
                        TextStyle(
                          fontSize: widget.compact
                              ? AppSizes.fontXXSmall
                              : AppSizes.fontXSmall,
                          color: colors.textPrimary,
                        ),
                  ),
                ),
              const SizedBox(width: 6),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: widget.compact ? 14 : 16,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
