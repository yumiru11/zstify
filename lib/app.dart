import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'models/models.dart';
import 'pages/app_shell.dart';
import 'services/app_scope.dart';
import 'services/history_controller.dart';
import 'services/settings_controller.dart';
import 'services/task_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/app_background.dart';

class ZstifyApp extends StatefulWidget {
  const ZstifyApp({
    super.key,
    required this.settings,
    required this.history,
    required this.task,
  });

  final SettingsController settings;
  final HistoryController history;
  final TaskController task;

  @override
  State<ZstifyApp> createState() => _ZstifyAppState();
}

class _ZstifyAppState extends State<ZstifyApp> {
  int _themeSignature = 0;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  /// The root only rebuilds when a setting that influences the theme or the
  /// palette changes. Blur / dim slider drags are handled by [AppBackground]
  /// and the appearance tab themselves, so they stay buttery smooth.
  int _signatureOf(SettingsController s) {
    return Object.hash(
      s.themeMode,
      s.colorSource,
      s.presetIndex,
      s.schemeVariant,
      s.contrastLevel,
      s.monetSeedArgb,
      s.hasBackgroundImage,
      s.backgroundPath,
      s.languageCode,
    );
  }

  void _onSettingsChanged() {
    final next = _signatureOf(widget.settings);
    if (next == _themeSignature) return;
    _themeSignature = next;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    _themeSignature = _signatureOf(settings);
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final dynamicReady = lightDynamic != null && darkDynamic != null;
        final useDynamic = settings.colorSource == ColorSource.dynamic && dynamicReady;
        final ColorScheme lightScheme;
        final ColorScheme darkScheme;
        if (useDynamic) {
          lightScheme = lightDynamic;
          darkScheme = darkDynamic;
        } else {
          lightScheme = ColorScheme.fromSeed(
            seedColor: settings.seedColor,
            brightness: Brightness.light,
            dynamicSchemeVariant: settings.schemeVariant,
            contrastLevel: settings.contrastLevel,
          );
          darkScheme = ColorScheme.fromSeed(
            seedColor: settings.seedColor,
            brightness: Brightness.dark,
            dynamicSchemeVariant: settings.schemeVariant,
            contrastLevel: settings.contrastLevel,
          );
        }
        final hasBackground = settings.hasBackgroundImage;
        final theme = buildAppTheme(scheme: lightScheme, hasBackground: hasBackground);
        final darkTheme = buildAppTheme(scheme: darkScheme, hasBackground: hasBackground);
        return AppScope(
          settings: settings,
          history: widget.history,
          task: widget.task,
          child: DynamicSchemesScope(
            light: lightDynamic,
            dark: darkDynamic,
            child: MaterialApp(
              title: 'Zstify',
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: darkTheme,
              themeMode: settings.themeMode,
              themeAnimationDuration: const Duration(milliseconds: 320),
              themeAnimationCurve: Curves.easeOutCubic,
              locale: settings.localeOverride,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) {
                final brightness = Theme.of(context).brightness;
                final isDark = brightness == Brightness.dark;
                final overlay = (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                  systemNavigationBarDividerColor: Colors.transparent,
                  systemNavigationBarContrastEnforced: false,
                  systemStatusBarContrastEnforced: false,
                );
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: overlay,
                  child: AppBackground(
                    settings: settings,
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: const AppShell(),
            ),
          ),
        );
      },
    );
  }
}
