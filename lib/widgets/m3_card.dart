import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'sym_icon.dart';

enum CardTone { low, strong, primary, secondary, tertiary }

/// Frosted tonal card following Material 3 surface roles: 30 dp corners,
/// soft gradient and hairline edge instead of shadows. With a wallpaper
/// background active the card stays translucent so the blurred image shows
/// through, matching the live preview card on the appearance page.
class M3Card extends StatelessWidget {
  const M3Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.radius = 30,
    this.tone = CardTone.low,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final double radius;
  final CardTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final isDark = scheme.brightness == Brightness.dark;
    final Color background;
    final Color foreground;
    final bool tonal;
    switch (tone) {
      case CardTone.low:
        background = palette.card;
        foreground = scheme.onSurface;
        tonal = false;
      case CardTone.strong:
        background = palette.cardStrong;
        foreground = scheme.onSurface;
        tonal = false;
      case CardTone.primary:
        background = scheme.primaryContainer.withValues(alpha: palette.hasBackground ? 0.86 : 1.0);
        foreground = scheme.onPrimaryContainer;
        tonal = true;
      case CardTone.secondary:
        background = scheme.secondaryContainer.withValues(alpha: palette.hasBackground ? 0.86 : 1.0);
        foreground = scheme.onSecondaryContainer;
        tonal = true;
      case CardTone.tertiary:
        background = scheme.tertiaryContainer.withValues(alpha: palette.hasBackground ? 0.86 : 1.0);
        foreground = scheme.onTertiaryContainer;
        tonal = true;
    }
    final tintSource = tonal ? foreground : scheme.primary;
    final base = background.withValues(alpha: 1.0);
    final gradientEnd = Color.alphaBlend(
      tintSource.withValues(alpha: tonal ? 0.10 : (isDark ? 0.12 : 0.07)),
      base,
    ).withValues(alpha: background.a);
    final borderColor = tonal
        ? foreground.withValues(alpha: isDark ? 0.14 : 0.08)
        : (isDark
              ? Colors.white.withValues(alpha: palette.hasBackground ? 0.10 : 0.06)
              : scheme.outlineVariant.withValues(alpha: palette.hasBackground ? 0.28 : 0.42));
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final content = IconTheme.merge(
      data: IconThemeData(color: foreground),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: Padding(padding: padding, child: child),
      ),
    );
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [background, gradientEnd],
        ),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, customBorder: shape, child: content),
      ),
    );
    return Padding(padding: margin, child: surface);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.trailing, this.padding = EdgeInsets.zero});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLargeEmphasized!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

/// Wraps a tappable surface with a springy Material 3 Expressive press scale.
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.pressedScale = 0.94, this.enabled = true});

  final Widget child;
  final double pressedScale;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(vsync: this, value: 1.0);

  void _down(PointerDownEvent _) {
    if (!widget.enabled) return;
    _controller.animateTo(widget.pressedScale, duration: const Duration(milliseconds: 110), curve: Curves.easeOutCubic);
  }

  void _release() {
    if (!widget.enabled) return;
    final simulation = SpringSimulation(Springs.standardFastSpatial, _controller.value, 1.0, _controller.velocity);
    _controller.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _down,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(scale: _controller.value, child: child),
        child: widget.child,
      ),
    );
  }
}

class TonePill extends StatelessWidget {
  const TonePill({super.key, required this.label, this.icon, this.background, this.foreground, this.dense = false});

  final String label;
  final IconData? icon;
  final Color? background;
  final Color? foreground;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = background ?? scheme.secondaryContainer;
    final fg = foreground ?? scheme.onSecondaryContainer;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 12, vertical: dense ? 5 : 7),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            SymIcon(icon!, size: dense ? 15 : 17, color: fg, fill: 1, weight: 500),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(color: fg, fontSize: dense ? 11.5 : 12.5, fontWeight: FontWeight.w600, letterSpacing: 0.1),
          ),
        ],
      ),
    );
  }
}
