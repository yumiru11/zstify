import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/layout.dart';
import '../l10n/l10n.dart';
import '../services/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/expressive_nav_bar.dart';
import '../widgets/progress_sheet.dart';
import 'appearance_tab.dart';
import 'compress_tab.dart';
import 'extract_tab.dart';
import 'history_tab.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with SingleTickerProviderStateMixin {
  int _index = 0;
  int? _fromIndex;

  late final AnimationController _tabController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  // The outgoing tab is gone in ~80 ms and the incoming one starts rising at
  // ~58 ms, so a tap feels immediate; the brief overlap happens while the
  // outgoing page is already nearly transparent, so frosted cards never ghost.
  static const double _outEnd = 0.34;
  static const double _inStart = 0.24;
  static final Interval _outInterval = const Interval(0.0, _outEnd, curve: Curves.easeOutCubic);
  static final Interval _inInterval = const Interval(_inStart, 1.0, curve: Curves.easeOutCubic);

  // Built once so tab state (selected files, scroll offsets) survives every
  // frame of the transition without rebuilding the pages.
  late final List<Widget> _tabs = [
    CompressTab(onOpenAppearance: () => _goTo(3)),
    ExtractTab(onOpenAppearance: () => _goTo(3)),
    HistoryTab(onOpenAppearance: () => _goTo(3)),
    const AppearanceTab(),
  ];

  void _goTo(int index) {
    if (index == _index) return;
    if (_tabController.isAnimating) {
      _tabController.stop();
    }
    setState(() {
      _fromIndex = _index;
      _index = index;
    });
    _tabController.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _fromIndex = null);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTabs() {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        final t = _tabController.value;
        final from = _fromIndex;
        final animating = from != null && from != _index;
        // Paint hidden tabs first, the outgoing tab, then the incoming tab on top.
        final order = List<int>.generate(_tabs.length, (i) => i);
        order.sort((a, b) {
          int rank(int i) => i == _index ? 2 : (animating && i == from ? 1 : 0);
          final byRank = rank(a).compareTo(rank(b));
          return byRank != 0 ? byRank : a.compareTo(b);
        });
        final children = <Widget>[];
        for (final i in order) {
          final isCurrent = i == _index;
          final isOutgoing = animating && i == from;
          final visible = isCurrent || isOutgoing;
          double opacity = 1.0;
          double scale = 1.0;
          if (animating && isCurrent) {
            // Incoming tab waits until the outgoing one has faded out, then
            // fades and scales in — the two tabs never overlap, so translucent
            // cards never ghost through each other.
            final p = _inInterval.transform(t);
            opacity = p;
            scale = 0.96 + 0.04 * p;
          } else if (isOutgoing) {
            final p = _outInterval.transform(t);
            opacity = 1 - p;
            scale = 1 - 0.03 * p;
          }
          children.add(
            // The key must live on the direct Stack child: without it,
            // reordering the list (outgoing / incoming paint order) makes
            // Flutter re-inflate every tab subtree on each switch.
            Positioned.fill(
              key: ValueKey('tab-slot-$i'),
              child: Offstage(
                offstage: !visible,
                child: TickerMode(
                  enabled: visible,
                  child: IgnorePointer(
                    ignoring: !isCurrent,
                    child: Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: scale,
                        // Cached raster per tab: fading/scaling composites a
                        // texture instead of re-recording the whole page.
                        child: RepaintBoundary(child: _tabs[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return ClipRect(
          child: Stack(fit: StackFit.expand, children: children),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final palette = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    // With a wallpaper active the bottom band is a translucent glass strip
    // instead of an opaque wash, so the image continues smoothly to the edge.
    final band = palette.hasBackground ? scheme.surfaceContainerLow.withValues(alpha: 0.72) : appSurfaceWash(scheme);
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: SafeArea(bottom: false, child: _buildTabs()),
      bottomNavigationBar: RepaintBoundary(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Content scrolls behind the floating pill and fades into the
            // band underneath, so nothing peeks around the rounded bar.
            IgnorePointer(
              child: SizedBox(
                height: kNavScrimFade,
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [band.withValues(alpha: 0.0), band],
                    ),
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(color: band),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: scope.task,
                    builder: (context, _) {
                      if (!scope.task.active) return const SizedBox.shrink();
                      return ActiveTaskPill(task: scope.task);
                    },
                  ),
                  SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(16, 0, 16, kNavBarBottomGap),
                    child: Material(
                      color: palette.navGlass,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ExpressiveNavBar(
                          selectedIndex: _index,
                          onSelected: _goTo,
                          destinations: [
                            NavDestination(icon: Symbols.compress_rounded, label: l10n.navCompress),
                            NavDestination(icon: Symbols.unarchive_rounded, label: l10n.navExtract),
                            NavDestination(icon: Symbols.history_rounded, label: l10n.navHistory),
                            NavDestination(icon: Symbols.palette_rounded, label: l10n.navAppearance),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
