import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/app_scope.dart';
import '../services/native_service.dart';
import '../services/settings_controller.dart';
import '../widgets/app_background.dart';
import '../widgets/m3_card.dart';
import '../widgets/sym_icon.dart';
import '../widgets/ui_kit.dart';

class AppearanceTab extends StatefulWidget {
  const AppearanceTab({super.key});

  @override
  State<AppearanceTab> createState() => _AppearanceTabState();
}

class _AppearanceTabState extends State<AppearanceTab> {
  bool _pickingBackground = false;
  String? _zstdVersion;

  @override
  void initState() {
    super.initState();
    NativeService.instance.getZstdVersion().then((value) {
      if (mounted) setState(() => _zstdVersion = value);
    });
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickBackground(SettingsController settings) async {
    if (_pickingBackground || settings.isExtracting) return;
    setState(() => _pickingBackground = true);
    try {
      final result = await NativeService.instance.pickBackgroundImage();
      if (!mounted) return;
      if (result == null) return;
      final path = result['path'] as String?;
      if (path == null || path.isEmpty) {
        _toast(context.l10n.appearanceImageUnreadable);
        return;
      }
      final ok = await settings.setBackgroundImage(path);
      if (!mounted) return;
      final l10n = context.l10n;
      _toast(ok ? l10n.appearanceBgApplied : l10n.appearanceBgAppliedNoColor);
    } on NativeException catch (e) {
      _toast(localizeNativeError(context.l10n, e.message));
    } finally {
      if (mounted) setState(() => _pickingBackground = false);
    }
  }

  Future<void> _removeBackground(SettingsController settings) async {
    await settings.removeBackgroundImage();
    if (mounted) _toast(context.l10n.appearanceBgRemoved);
  }

  Future<void> _refreshMonet(SettingsController settings) async {
    if (!settings.hasBackgroundImage) {
      _toast(context.l10n.appearancePickBgFirst);
      return;
    }
    final ok = await settings.refreshMonet();
    if (!mounted) return;
    _toast(ok ? context.l10n.appearanceRecolored : context.l10n.appearanceExtractFailed);
  }

  Future<void> _selectSource(SettingsController settings, DynamicSchemesScope dynamicScope, ColorSource source) async {
    if (source == settings.colorSource) return;
    switch (source) {
      case ColorSource.dynamic:
        if (!dynamicScope.supported) {
          _toast(context.l10n.appearanceDynamicUnsupported);
          return;
        }
        await settings.setColorSource(source);
      case ColorSource.monet:
        if (!settings.hasBackgroundImage) {
          _toast(context.l10n.appearancePickBgForMonet);
          return;
        }
        if (!settings.hasMonet) {
          final ok = await settings.refreshMonet();
          if (!mounted) return;
          if (!ok) {
            _toast(context.l10n.appearanceExtractFailed);
            return;
          }
        }
        await settings.setColorSource(source);
      case ColorSource.preset:
        await settings.setColorSource(source);
    }
  }

  Future<void> _confirmReset(SettingsController settings) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: appModalBarrierColor(context),
      builder: (ctx) => AlertDialog(
        icon: const SymIcon(Symbols.restart_alt_rounded, size: 28),
        title: Text(l10n.appearanceResetTitle),
        content: Text(l10n.appearanceResetBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l10n.appearanceReset)),
        ],
      ),
    );
    if (ok == true) {
      await settings.resetAppearance();
      if (mounted) _toast(l10n.appearanceRestored);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final settings = scope.settings;
    final dynamicScope = DynamicSchemesScope.of(context);
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final l10n = context.l10n;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 126 + MediaQuery.viewPaddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeader(
                title: l10n.appearanceTitle,
                subtitle: l10n.appearanceSubtitle,
                trailing: IconButton.filledTonal(
                  onPressed: () => _confirmReset(settings),
                  icon: const SymIcon(Symbols.restart_alt_rounded, size: 22),
                  tooltip: l10n.appearanceReset,
                ),
              ),
              const SizedBox(height: 18),
              _buildPreviewCard(settings, theme, scheme),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.appearanceSectionBackground, subtitle: l10n.appearanceSectionBackgroundSub),
              const SizedBox(height: 10),
              _buildBackgroundCard(settings, theme, scheme),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.appearanceSectionColor, subtitle: l10n.appearanceSectionColorSub),
              const SizedBox(height: 10),
              _buildColorCard(settings, dynamicScope, theme, scheme),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.appearanceSectionDark, subtitle: l10n.appearanceSectionDarkSub),
              const SizedBox(height: 10),
              _buildDarkModeCard(settings, theme, scheme),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.appearanceSectionLanguage, subtitle: l10n.appearanceSectionLanguageSub),
              const SizedBox(height: 10),
              _buildLanguageCard(settings, theme, scheme),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.appearanceSectionAbout, subtitle: l10n.appearanceSectionAboutSub),
              const SizedBox(height: 10),
              _buildAboutCard(theme, scheme),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreviewCard(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final hasBg = settings.hasBackgroundImage;
    final content = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: Symbols.compress_rounded,
                size: 36,
                radius: 12,
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 9),
              Text(
                'Zstify',
                style: theme.textTheme.titleMediumEmphasized!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const Spacer(),
              TonePill(
                dense: true,
                icon: _sourceIcon(settings.colorSource),
                label: l10n.colorSourceName(settings.colorSource),
                background: scheme.surfaceContainerHigh,
                foreground: scheme.onSurface,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.appearancePreviewLive,
            style: theme.textTheme.headlineSmallEmphasized!.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            l10n.appearancePreviewMeta(
              '${settings.blurSigma.round()}',
              '${(settings.dimAmount * 100).round()}',
              hasBg ? l10n.appearanceSourceWallpaper : l10n.appearanceSourceGradient,
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  l10n.appearanceSampleButton,
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  l10n.appearanceSecondaryAction,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final isDark = scheme.brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 200),
        child: hasBg
            ? AppBackground(settings: settings, child: content)
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.surfaceContainerLow,
                      Color.alphaBlend(
                        scheme.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                        scheme.surfaceContainerLow,
                      ),
                    ],
                  ),
                ),
                child: content,
              ),
      ),
    );
  }

  IconData _sourceIcon(ColorSource source) {
    return switch (source) {
      ColorSource.monet => Symbols.colorize_rounded,
      ColorSource.preset => Symbols.palette_rounded,
      ColorSource.dynamic => Symbols.auto_awesome_rounded,
    };
  }

  Widget _buildBackgroundCard(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final hasBg = settings.hasBackgroundImage;
    final processing = _pickingBackground || settings.isExtracting;
    final path = settings.backgroundPath;
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasBg && path != null)
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(path),
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stack) => Container(
                      width: 64,
                      height: 64,
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: SymIcon(Symbols.wallpaper_rounded, color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appearanceBgAppliedTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.appearanceBgAppliedDesc,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                CircleIconBadge(
                  icon: Symbols.wallpaper_rounded,
                  size: 52,
                  background: scheme.secondaryContainer,
                  foreground: scheme.onSecondaryContainer,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.appearanceBgNoneTitle,
                        style: theme.textTheme.titleSmallEmphasized!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(l10n.appearanceBgNoneDesc, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: processing ? null : () => _pickBackground(settings),
                icon: SymIcon(hasBg ? Symbols.add_photo_alternate_rounded : Symbols.photo_library_rounded, size: 20),
                label: Text(hasBg ? l10n.appearanceChangeImage : l10n.appearanceChooseImage),
              ),
              if (hasBg)
                OutlinedButton.icon(
                  onPressed: processing ? null : () => _removeBackground(settings),
                  icon: const SymIcon(Symbols.delete_rounded, size: 18),
                  label: Text(l10n.appearanceRemoveBg),
                ),
            ],
          ),
          if (processing) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.appearanceProcessing,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: hasBg
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      LabeledSlider(
                        label: l10n.appearanceBlur,
                        valueLabel: '${settings.blurSigma.round()} σ',
                        description: l10n.appearanceBlurDesc,
                        value: settings.blurSigma,
                        min: 0,
                        max: 40,
                        divisions: 80,
                        onChanged: (v) => settings.previewBlur(v),
                        onChangeEnd: (_) => settings.commitBackgroundEffects(),
                      ),
                      LabeledSlider(
                        label: l10n.appearanceDim,
                        valueLabel: '${(settings.dimAmount * 100).round()}%',
                        description: l10n.appearanceDimDesc,
                        value: settings.dimAmount,
                        min: 0,
                        max: 0.75,
                        divisions: 30,
                        onChanged: (v) => settings.previewDim(v),
                        onChangeEnd: (_) => settings.commitBackgroundEffects(),
                      ),
                    ],
                  )
                : Text(
                    l10n.appearanceBlurHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorCard(
    SettingsController settings,
    DynamicSchemesScope dynamicScope,
    ThemeData theme,
    ColorScheme scheme,
  ) {
    final l10n = context.l10n;
    final source = settings.colorSource;
    final dynamicSupported = dynamicScope.supported;
    final effectiveSource = source == ColorSource.dynamic && !dynamicSupported ? ColorSource.preset : source;
    final contrast = kContrastOptions
        .map((c) => c.value)
        .reduce((a, b) => (a - settings.contrastLevel).abs() <= (b - settings.contrastLevel).abs() ? a : b);
    final styleDisabled = effectiveSource == ColorSource.dynamic;
    final buttonStyle = ButtonStyle(
      visualDensity: VisualDensity.compact,
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
      textStyle: WidgetStatePropertyAll(theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
    );
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<ColorSource>(
            segments: [
              ButtonSegment(value: ColorSource.monet, label: Text(l10n.colorSourceMonet)),
              ButtonSegment(value: ColorSource.preset, label: Text(l10n.colorSourcePreset)),
              ButtonSegment(value: ColorSource.dynamic, label: Text(l10n.colorSourceDynamic), enabled: dynamicSupported),
            ],
            selected: {effectiveSource},
            onSelectionChanged: (selection) => _selectSource(settings, dynamicScope, selection.first),
            showSelectedIcon: false,
            style: buttonStyle,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.colorSourceDesc(effectiveSource),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (!dynamicSupported)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.appearanceDynamicNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          if (effectiveSource == ColorSource.preset)
            _buildPresetGrid(settings, theme, scheme)
          else if (effectiveSource == ColorSource.monet)
            _buildMonetSection(settings, theme, scheme)
          else
            InfoBanner(
              icon: Symbols.auto_awesome_rounded,
              text: l10n.appearanceDynamicBanner,
            ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Text(
            l10n.appearanceColorStyle,
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in kSchemeVariants)
                ChoiceChip(
                  label: Text(l10n.variantName(option.variant)),
                  selected: settings.schemeVariant == option.variant,
                  onSelected: styleDisabled ? null : (_) => settings.setSchemeVariant(option.variant),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            styleDisabled ? l10n.appearanceStyleDisabledNote : l10n.variantDesc(settings.schemeVariant),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.appearanceContrast,
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Opacity(
            opacity: styleDisabled ? 0.5 : 1,
            child: IgnorePointer(
              ignoring: styleDisabled,
              child: SegmentedButton<double>(
                segments: [
                  for (final option in kContrastOptions) ButtonSegment(value: option.value, label: Text(l10n.contrastName(option.value))),
                ],
                selected: {contrast},
                onSelectionChanged: (selection) => settings.setContrastLevel(selection.first),
                showSelectedIcon: false,
                style: buttonStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetGrid(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.appearancePresetSeed,
          style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const columns = 4;
            const gap = 8.0;
            final itemWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: 12,
              children: [
                for (var i = 0; i < kSeedPresets.length; i++)
                  SizedBox(
                    width: itemWidth,
                    child: _PresetTile(
                      preset: kSeedPresets[i],
                      label: l10n.seedName(i),
                      selected: settings.colorSource == ColorSource.preset && settings.presetIndex == i,
                      onTap: () => settings.setPresetIndex(i),
                      theme: theme,
                      scheme: scheme,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildMonetSection(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final colors = settings.monetColors;
    final extracting = settings.isExtracting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appearanceMonetTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    settings.hasMonet
                        ? l10n.appearanceMonetSeed(hexColor(settings.monetSeed ?? scheme.primary))
                        : l10n.appearanceMonetNone,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: extracting || !settings.hasBackgroundImage ? null : () => _refreshMonet(settings),
              icon: extracting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: scheme.primary),
                    )
                  : const SymIcon(Symbols.refresh_rounded, size: 18),
              label: Text(extracting ? l10n.appearanceExtracting : l10n.appearanceRecolor),
            ),
          ],
        ),
        if (colors.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              for (final color in colors.take(6))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ] else ...[
          const SizedBox(height: 12),
          InfoBanner(
            icon: Symbols.colorize_rounded,
            text: settings.hasBackgroundImage ? l10n.appearanceMonetHintRefresh : l10n.appearanceMonetHintPick,
          ),
        ],
      ],
    );
  }

  Widget _buildDarkModeCard(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: SegmentedButton<ThemeMode>(
        segments: [
          ButtonSegment(value: ThemeMode.system, label: Text(l10n.appearanceThemeSystem)),
          ButtonSegment(value: ThemeMode.light, label: Text(l10n.appearanceThemeLight)),
          ButtonSegment(value: ThemeMode.dark, label: Text(l10n.appearanceThemeDark)),
        ],
        selected: {settings.themeMode},
        onSelectionChanged: (selection) => settings.setThemeMode(selection.first),
        showSelectedIcon: false,
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6, vertical: 8)),
          textStyle: WidgetStatePropertyAll(theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _buildLanguageCard(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final options = <(String?, String)>[
      (null, l10n.appearanceLangSystem),
      ('zh', l10n.appearanceLangChinese),
      ('zh_MS', l10n.appearanceLangMicrosoft),
      ('en', l10n.appearanceLangEnglish),
      ('ja', l10n.appearanceLangJapanese),
      ('ko', l10n.appearanceLangKorean),
    ];
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              avatar: option.$1 == null ? const SymIcon(Symbols.language_rounded, size: 18) : null,
              label: Text(option.$2),
              selected: settings.languageCode == option.$1,
              onSelected: (_) => settings.setLanguageCode(option.$1),
            ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AboutRow(icon: Symbols.grid_view_rounded, label: l10n.appearanceAboutApp, value: 'Zstify 1.0.4', theme: theme, scheme: scheme),
          _AboutRow(
            icon: Symbols.compress_rounded,
            label: l10n.appearanceAboutEngine,
            value: 'Zstandard ${_zstdVersion ?? '1.6.0'}',
            theme: theme,
            scheme: scheme,
          ),
          _AboutRow(
            icon: Symbols.palette_rounded,
            label: l10n.appearanceAboutUi,
            value: 'Material 3 Expressive',
            theme: theme,
            scheme: scheme,
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SymIcon(Symbols.lock_rounded, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.appearancePrivacy,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  showLicensePage(context: context, applicationName: 'Zstify', applicationVersion: '1.0.4'),
              icon: const SymIcon(Symbols.description_rounded, size: 18),
              label: Text(l10n.appearanceLicenses),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.preset,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.theme,
    required this.scheme,
  });

  final SeedPreset preset;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: preset.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : scheme.outlineVariant.withValues(alpha: 0.45),
                  width: selected ? 3 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: preset.color.withValues(alpha: selected ? 0.45 : 0.22),
                    blurRadius: selected ? 14 : 8,
                    spreadRadius: -2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: selected ? SymIcon(Symbols.check_rounded, size: 21, color: Colors.white, weight: 800) : null,
            ),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.theme,
    required this.scheme,
  });

  final IconData icon;
  final String label;
  final String value;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SymIcon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
