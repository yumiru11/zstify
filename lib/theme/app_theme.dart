import 'package:material_ui/material_ui.dart';

/// Palette roles shared by cards, sheets and the app shell.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.card,
    required this.cardStrong,
    required this.navGlass,
    required this.inputFill,
    this.hasBackground = false,
  });

  final Color card;
  final Color cardStrong;
  final Color navGlass;
  final Color inputFill;
  final bool hasBackground;

  static AppPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppPalette>() ?? paletteFor(theme.colorScheme, hasBackground: false);
  }

  @override
  AppPalette copyWith({Color? card, Color? cardStrong, Color? navGlass, Color? inputFill, bool? hasBackground}) {
    return AppPalette(
      card: card ?? this.card,
      cardStrong: cardStrong ?? this.cardStrong,
      navGlass: navGlass ?? this.navGlass,
      inputFill: inputFill ?? this.inputFill,
      hasBackground: hasBackground ?? this.hasBackground,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      card: Color.lerp(card, other.card, t)!,
      cardStrong: Color.lerp(cardStrong, other.cardStrong, t)!,
      navGlass: Color.lerp(navGlass, other.navGlass, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      hasBackground: t < 0.5 ? hasBackground : other.hasBackground,
    );
  }
}

AppPalette paletteFor(ColorScheme scheme, {required bool hasBackground}) {
  // Frosted-glass surfaces: the blurred wallpaper (or the theme gradient)
  // stays visible through cards while text keeps enough contrast.
  return AppPalette(
    hasBackground: hasBackground,
    card: scheme.surfaceContainerLow.withValues(alpha: hasBackground ? 0.66 : 0.86),
    cardStrong: scheme.surfaceContainerHigh.withValues(alpha: hasBackground ? 0.76 : 0.94),
    navGlass: scheme.surfaceContainer.withValues(alpha: hasBackground ? 0.86 : 1.0),
    inputFill: scheme.surfaceContainerHighest.withValues(alpha: hasBackground ? 0.62 : 0.86),
  );
}

/// Soft primary wash used at the bottom of the default surface gradient.
Color appSurfaceWash(ColorScheme scheme) {
  final isDark = scheme.brightness == Brightness.dark;
  return Color.alphaBlend(scheme.primary.withValues(alpha: isDark ? 0.10 : 0.07), scheme.surface);
}

ThemeData buildAppTheme({required ColorScheme scheme, required bool hasBackground}) {
  final isDark = scheme.brightness == Brightness.dark;
  final palette = paletteFor(scheme, hasBackground: hasBackground);
  final typography = Typography.material2025(colorScheme: scheme);
  final textTheme = isDark ? typography.white : typography.black;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    typography: typography,
    // The background lives behind the Navigator (AppBackground), so every
    // page must stay transparent; otherwise pushing a route hides the image.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: scheme.surface,
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZstifyPageTransitionsBuilder(),
        TargetPlatform.iOS: ZstifyPageTransitionsBuilder(),
        TargetPlatform.macOS: ZstifyPageTransitionsBuilder(),
        TargetPlatform.linux: ZstifyPageTransitionsBuilder(),
        TargetPlatform.windows: ZstifyPageTransitionsBuilder(),
      },
    ),
    extensions: [palette],
    iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primary.withValues(alpha: 0.28),
      selectionHandleColor: scheme.primary,
    ),
    cardTheme: CardThemeData(
      color: palette.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      variant: StyleVariant.material3Expressive,
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(textTheme.labelLargeEmphasized!.copyWith(fontWeight: FontWeight.w700)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
      ),
    ),
    elevatedButtonTheme: const ElevatedButtonThemeData(variant: StyleVariant.material3Expressive),
    outlinedButtonTheme: const OutlinedButtonThemeData(variant: StyleVariant.material3Expressive),
    textButtonTheme: TextButtonThemeData(
      variant: StyleVariant.material3Expressive,
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(textTheme.labelLargeEmphasized!.copyWith(fontWeight: FontWeight.w700)),
      ),
    ),
    iconButtonTheme: const IconButtonThemeData(variant: StyleVariant.material3Expressive),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      variant: StyleVariant.material3Expressive,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    loadingIndicatorTheme: LoadingIndicatorThemeData(
      color: scheme.primary,
      containerColor: scheme.primaryContainer,
      containerShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 16,
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.surfaceContainerHighest,
      secondaryActiveTrackColor: scheme.primary.withValues(alpha: 0.4),
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
      activeTickMarkColor: scheme.onPrimary.withValues(alpha: 0.65),
      inactiveTickMarkColor: scheme.onSurfaceVariant.withValues(alpha: 0.45),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 0, pressedElevation: 0),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
      valueIndicatorColor: scheme.primary,
      valueIndicatorTextStyle: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w800, fontSize: 14),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? scheme.onPrimary : scheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? scheme.primary : scheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? Colors.transparent : scheme.outline;
      }),
      trackOutlineWidth: const WidgetStatePropertyAll(2),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: palette.inputFill,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.8)),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
      floatingLabelStyle: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh.withValues(alpha: 0.96),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      titleTextStyle: textTheme.titleLargeEmphasized!.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow.withValues(alpha: 0.92),
      modalBackgroundColor: scheme.surfaceContainerLow.withValues(alpha: 0.92),
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.4),
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      clipBehavior: Clip.antiAlias,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentTextStyle: TextStyle(
        color: scheme.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      actionTextColor: scheme.inversePrimary,
      showCloseIcon: true,
      closeIconColor: scheme.onInverseSurface.withValues(alpha: 0.8),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.6), thickness: 1, space: 1),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.9)),
      labelStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: scheme.onSecondaryContainer,
      ),
      selectedColor: scheme.secondaryContainer,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      checkmarkColor: scheme.onSecondaryContainer,
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600)),
        side: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.9));
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? scheme.secondaryContainer : Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
        }),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: scheme.inverseSurface, borderRadius: BorderRadius.circular(8)),
      textStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 12, fontWeight: FontWeight.w500),
      waitDuration: const Duration(milliseconds: 500),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      linearMinHeight: 6,
    ),
  );
}

/// Fade-through page transition that keeps the shared background visible.
///
/// Invariant: the wallpaper lives in a single layer behind the Navigator and
/// every page is translucent, so two pages must never be on screen at once —
/// any cross-fade would composite both pages' frosted cards and text through
/// each other. This builder therefore runs strictly sequential phases:
///
///  * push: the outgoing page fades/scales out during the first half, then
///    the incoming page fades/scales in during the second half;
///  * pop: the popped page fades/scales out during the first half, then the
///    page underneath fades/scales back in during the second half.
///
/// The background layer is never painted, dimmed or animated by the
/// transition, so it stays perfectly still on every push and pop. The outgoing
/// page is driven directly by `secondaryAnimation` instead of
/// `delegatedTransition`, which some Material route mixes do not forward.
class ZstifyPageTransitionsBuilder extends PageTransitionsBuilder {
  const ZstifyPageTransitionsBuilder();

  static const Duration _duration = Duration(milliseconds: 340);
  static const double _split = 0.5;

  // Route's own animation (forward = entering, reverse = leaving).
  static final Animatable<double> _enterFade = Tween<double>(
    begin: 0.0,
    end: 1.0,
  ).chain(CurveTween(curve: const Interval(_split, 1.0, curve: Curves.easeOut)));
  static final Animatable<double> _enterScale = Tween<double>(
    begin: 0.96,
    end: 1.0,
  ).chain(CurveTween(curve: const Interval(_split, 1.0, curve: Curves.easeOutCubic)));
  static final Animatable<double> _exitFade = Tween<double>(
    begin: 1.0,
    end: 0.0,
  ).chain(CurveTween(curve: const Interval(0.0, _split, curve: Curves.easeOut)));
  static final Animatable<double> _exitScale = Tween<double>(
    begin: 1.0,
    end: 0.97,
  ).chain(CurveTween(curve: const Interval(0.0, _split, curve: Curves.easeOut)));

  // secondaryAnimation: 0 → 1 while another route covers this one, and
  // 1 → 0 while that route is popped and this one is revealed again.
  static final Animatable<double> _coveredFade = Tween<double>(
    begin: 1.0,
    end: 0.0,
  ).chain(CurveTween(curve: const Interval(0.0, _split, curve: Curves.easeOut)));
  static final Animatable<double> _coveredScale = Tween<double>(
    begin: 1.0,
    end: 0.97,
  ).chain(CurveTween(curve: const Interval(0.0, _split, curve: Curves.easeOut)));

  @override
  Duration get transitionDuration => _duration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Covered by a route above (or revealed when it pops): a plain mapping on
    // secondaryAnimation runs both directions sequentially.
    final covered = FadeTransition(
      opacity: _coveredFade.animate(secondaryAnimation),
      child: ScaleTransition(scale: _coveredScale.animate(secondaryAnimation), child: child),
    );
    // This route's own enter / exit.
    return DualTransitionBuilder(
      animation: animation,
      forwardBuilder: (context, animation, child) {
        // Pushed: fade in only after the previous page has faded out.
        return FadeTransition(
          opacity: _enterFade.animate(animation),
          child: ScaleTransition(scale: _enterScale.animate(animation), child: child),
        );
      },
      reverseBuilder: (context, animation, child) {
        // Popped: fade out first.
        return IgnorePointer(
          ignoring: animation.status == AnimationStatus.forward,
          child: FadeTransition(
            opacity: _exitFade.animate(animation),
            child: ScaleTransition(scale: _exitScale.animate(animation), child: child),
          ),
        );
      },
      child: covered,
    );
  }
}

/// Softer scrim for modal sheets and dialogs so the wallpaper stays legible
/// instead of dropping to near-black the moment a sheet opens.
Color appModalBarrierColor(BuildContext context) {
  return Colors.black.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.34 : 0.24);
}
