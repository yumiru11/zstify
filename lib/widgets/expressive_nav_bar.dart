import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'm3_card.dart';
import 'sym_icon.dart';

class NavDestination {
  const NavDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Icon literals are const so icon tree-shaking keeps them in release builds.
const List<NavDestination> kAppDestinations = [
  NavDestination(icon: Symbols.compress_rounded, label: '压缩'),
  NavDestination(icon: Symbols.unarchive_rounded, label: '解压'),
  NavDestination(icon: Symbols.history_rounded, label: '记录'),
  NavDestination(icon: Symbols.palette_rounded, label: '外观'),
];

/// Material 3 Expressive navigation bar.
///
/// A single spring drives the indicator position. Every icon derives its fill
/// axis (0 -> 1), weight axis (400 -> 700) and tint from its distance to the
/// indicator, so the glyph morphs continuously while the pill travels.
class ExpressiveNavBar extends StatefulWidget {
  const ExpressiveNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.destinations = kAppDestinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<NavDestination> destinations;

  @override
  State<ExpressiveNavBar> createState() => _ExpressiveNavBarState();
}

class _ExpressiveNavBarState extends State<ExpressiveNavBar> with SingleTickerProviderStateMixin {
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 520,
    ratio: 0.72,
  );

  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(covariant ExpressiveNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _springTo(widget.selectedIndex);
    }
  }

  void _springTo(int index) {
    final target = index.toDouble();
    if ((_controller.value - target).abs() < 0.001) return;
    _controller.animateWith(SpringSimulation(_spring, _controller.value, target, _controller.velocity));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = widget.destinations.length;
    return SizedBox(
      height: 68,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / count;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final raw = _controller.value;
              final pos = raw.clamp(0.0, (count - 1).toDouble());
              final fraction = raw - raw.floorToDouble();
              final stretch = math.sin(math.pi * fraction).abs();
              final indicatorWidth = 64.0 + 16.0 * stretch;
              final indicatorLeft = pos * itemWidth + (itemWidth - indicatorWidth) / 2;
              return Stack(
                children: [
                  Positioned(
                    left: indicatorLeft,
                    top: 8,
                    width: indicatorWidth,
                    height: 32,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < count; i++)
                        Expanded(
                          child: _NavItem(
                            destination: widget.destinations[i],
                            selection: (1 - (pos - i).abs()).clamp(0.0, 1.0),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              widget.onSelected(i);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selection,
    required this.onTap,
  });

  final NavDestination destination;
  final double selection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconColor = Color.lerp(scheme.onSurfaceVariant, scheme.onSecondaryContainer, selection)!;
    final labelColor = Color.lerp(scheme.onSurfaceVariant, scheme.onSurface, selection)!;
    final labelWeight = FontWeight.lerp(FontWeight.w500, FontWeight.w700, selection)!;
    return PressableScale(
      pressedScale: 0.9,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 32,
              child: Center(
                child: SymIcon(
                  destination.icon,
                  size: 24,
                  color: iconColor,
                  fill: selection,
                  weight: 400 + 300 * selection,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.25,
                letterSpacing: 0.2,
                color: labelColor,
                fontWeight: labelWeight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
