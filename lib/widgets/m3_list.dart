import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'm3_card.dart';
import 'ui_kit.dart';

/// Section caption above a group of list rows.
///
/// Mirrors the Material You settings layout: a small bold label tinted with
/// the primary role, indented to align with the row content.
class M3SectionLabel extends StatelessWidget {
  const M3SectionLabel(this.label, {super.key, this.trailing, this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 10)});

  final String label;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A single rounded settings-style row with a circular icon badge, title,
/// optional subtitle and trailing widget.
///
/// Uses the shared frosted [M3Card] surface so the wallpaper stays visible
/// behind every row, and switches to the secondary container tone when
/// selected.
class M3ListRow extends StatelessWidget {
  const M3ListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.iconBackground,
    this.iconForeground,
    this.iconSize = 46,
    this.radius = 26,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 12),
    this.margin = EdgeInsets.zero,
    this.titleMaxLines = 1,
    this.subtitleMaxLines = 1,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  final Color? iconBackground;
  final Color? iconForeground;
  final double iconSize;
  final double radius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final int titleMaxLines;
  final int subtitleMaxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final foreground = selected ? scheme.onSecondaryContainer : scheme.onSurface;
    final subtitleColor = selected ? scheme.onSecondaryContainer.withValues(alpha: 0.78) : scheme.onSurfaceVariant;
    final badgeBackground =
        iconBackground ??
        (selected
            ? scheme.onSecondaryContainer.withValues(alpha: 0.14)
            : scheme.secondaryContainer.withValues(alpha: palette.hasBackground ? 0.9 : 1.0));
    final badgeForeground = iconForeground ?? scheme.onSecondaryContainer;
    return M3Card(
      radius: radius,
      margin: margin,
      padding: padding,
      tone: selected ? CardTone.secondary : CardTone.low,
      onTap: onTap,
      child: Row(
        children: [
          CircleIconBadge(icon: icon, size: iconSize, background: badgeBackground, foreground: badgeForeground),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: titleMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: subtitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: subtitleColor,
                      fontWeight: FontWeight.w400,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}
