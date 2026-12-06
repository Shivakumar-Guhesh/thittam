import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_animations.dart';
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
    if (widget.options.isEmpty) return;
    final colors = context.thittamColors;
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          Offset(0, button.size.height + 4),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(const Offset(0, 4)),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final double minWidth = button.size.width;
    final double maxWidth = math.max(minWidth, 340.0);

    final pickedIndex = await showMenu<int>(
      context: context,
      position: position,
      color: colors.surface,
      elevation: AppSizes.elevationMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        side: BorderSide(color: colors.uniformBorder),
      ),
      constraints: BoxConstraints(
        minWidth: minWidth,
        maxWidth: maxWidth,
        maxHeight: 360.0,
      ),
      items: [
        for (var i = 0; i < widget.options.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (widget.options[i].leading != null) ...[
                  widget.options[i].leading!,
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    widget.options[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      fontWeight: widget.options[i].value == widget.value
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: widget.options[i].value == widget.value
                          ? colors.textPrimary
                          : colors.textSecondary,
                    ),
                  ),
                ),
                if (widget.options[i].value == widget.value) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: colors.textPrimary,
                  ),
                ],
              ],
            ),
          ),
      ],
    );

    if (pickedIndex != null &&
        pickedIndex >= 0 &&
        pickedIndex < widget.options.length) {
      widget.onChanged(widget.options[pickedIndex].value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final selected = _selectedOption();
    final height = widget.compact ? 28.0 : AppSizes.inputHeight;
    final horizontalPadding = widget.compact ? 8.0 : 10.0;
    final radius = widget.compact
        ? AppSizes.radiusSmall
        : AppSizes.radiusMedium;
    final fontSize = widget.compact
        ? AppSizes.fontXXSmall
        : AppSizes.fontXSmall;

    final labelWidget = Text(
      selected?.label ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style:
          widget.textStyle ??
          TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            color: colors.textPrimary,
          ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _openMenu,
        child: AnimatedContainer(
          duration: AppAnimations.durationFast,
          height: height,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? colors.elevated,
            borderRadius: BorderRadius.circular(radius),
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
                Expanded(child: labelWidget)
              else
                Flexible(child: labelWidget),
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
