import 'package:flutter/material.dart';

import '../../theme/app_animations.dart';
import '../../theme/app_sizes.dart';
import '../../theme/app_theme.dart';

class UniformCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double borderRadius;
  final bool interactive;

  const UniformCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.backgroundColor,
    this.borderRadius = AppSizes.radiusLarge,
    this.interactive = false,
  });

  @override
  State<UniformCard> createState() => _UniformCardState();
}

class _UniformCardState extends State<UniformCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.thittamColors;
    final bool isInteractive = widget.interactive || widget.onTap != null;
    final borderColor = (isInteractive && _hovered)
        ? colors.uniformBorderHover
        : colors.uniformBorder;

    Widget content = AnimatedContainer(
      duration: AppAnimations.durationFast,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? colors.surface,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: borderColor, width: AppSizes.borderSmall),
      ),
      clipBehavior: Clip.antiAlias,
      child: widget.padding != null
          ? Padding(padding: widget.padding!, child: widget.child)
          : widget.child,
    );

    if (!isInteractive) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      ),
    );
  }
}
