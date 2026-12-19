import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/layout.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'sym_icon.dart';

/// Shared header used by the top-level tabs: large expressive title, quiet
/// subtitle and optional leading / trailing widgets.
class TabHeader extends StatelessWidget {
  const TabHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 12)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmallEmphasized!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

/// A rounded tonal square holding a single Material Symbol.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 44,
    this.background,
    this.foreground,
    this.radius,
    this.fill = 1,
    this.weight = 500,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;
  final double? radius;
  final double fill;
  final double weight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(radius ?? size * 0.32),
      ),
      child: SymIcon(
        icon,
        size: size * 0.5,
        color: foreground ?? scheme.onSecondaryContainer,
        fill: fill,
        weight: weight,
      ),
    );
  }
}

/// A circular tonal badge holding a single outlined Material Symbol.
///
/// This is the Material You settings-row motif: a quiet circle tinted with
/// the secondary container role, paired with a text column.
class CircleIconBadge extends StatelessWidget {
  const CircleIconBadge({
    super.key,
    required this.icon,
    this.size = 46,
    this.background,
    this.foreground,
    this.fill = 0,
    this.weight = 500,
  });

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;
  final double fill;
  final double weight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? scheme.secondaryContainer,
        shape: BoxShape.circle,
      ),
      child: SymIcon(
        icon,
        size: size * 0.48,
        color: foreground ?? scheme.onSecondaryContainer,
        fill: fill,
        weight: weight,
      ),
    );
  }
}

/// Small rounded notice used for tips and warnings.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.text,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String text;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = background ?? scheme.secondaryContainer;
    final fg = foreground ?? scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: SymIcon(icon, size: 18, color: fg, fill: 1, weight: 500),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: fg,
                fontSize: 13,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact icon + label pill used for the "保存到" destination rows.
class DestinationRow extends StatelessWidget {
  const DestinationRow({
    super.key,
    required this.label,
    required this.value,
    this.icon = Symbols.folder_open_rounded,
    this.onChange,
    this.onReset,
    this.changeLabel,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onChange;
  final VoidCallback? onReset;
  final String? changeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        IconBadge(
          icon: icon,
          size: 42,
          background: scheme.tertiaryContainer,
          foreground: scheme.onTertiaryContainer,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (onReset != null)
          IconButton(
            onPressed: onReset,
            icon: const SymIcon(Symbols.restart_alt_rounded, size: 20),
            tooltip: context.l10n.commonResetLocationTooltip,
          ),
        if (onChange != null)
          FilledButton.tonal(
            onPressed: onChange,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: const Size(0, 40),
            ),
            child: Text(changeLabel ?? context.l10n.commonChange),
          ),
      ],
    );
  }
}

/// A titled container used inside the appearance and options cards.
class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.description,
    this.onChangeEnd,
    this.enabled = true,
    this.labelBuilder,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final bool enabled;
  final String? description;
  final String Function(double value)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = enabled && onChanged != null;
    final clamped = value.clamp(min, max).toDouble();
    return Opacity(
      opacity: active ? 1.0 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  valueLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: clamped,
            min: min,
            max: max,
            divisions: divisions,
            label: labelBuilder?.call(clamped) ?? valueLabel,
            onChanged: active ? onChanged : null,
            onChangeEnd: active ? onChangeEnd : null,
          ),
        ],
      ),
    );
  }
}

/// Bottom-anchored primary action that floats above the navigation bar.
///
/// A short gradient fades scrolling content into an opaque surface band so
/// nothing peeks around the rounded navigation pill.
class PinnedActionBar extends StatelessWidget {
  const PinnedActionBar({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);
    // Translucent glass strip over the wallpaper instead of an opaque wash.
    final wash = palette.hasBackground
        ? scheme.surfaceContainerLow.withValues(alpha: 0.72)
        : appSurfaceWash(scheme);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IgnorePointer(
          child: SizedBox(
            height: 24,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [wash.withValues(alpha: 0.0), wash],
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(color: wash),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, pinnedActionBottom(context)),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ],
    );
  }
}
