
import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

/// Standard rounded card used across the app (Stitch 18px radius + 1px border).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final Border? border;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final bgColor = color ?? theme.cardTheme.color ?? theme.colorScheme.surface;
    final borderRadius = BorderRadius.circular(18);
    final resolvedBorder = border ??
        Border.all(
          color: isLight ? AppColors.stitchBorder : const Color(0xFF1E293B),
        );

    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: resolvedBorder,
      ),
      child: child,
    );

    return Material(
      color: bgColor,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: content,
            ),
    );
  }
}
