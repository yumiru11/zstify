import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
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
        _toast('无法读取所选图片');
        return;
      }
      final ok = await settings.setBackgroundImage(path);
      if (!mounted) return;
      _toast(ok ? '已应用背景图，并按 Monet 自动取色' : '已应用背景图，但未能提取主题色');
    } on NativeException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _pickingBackground = false);
    }
  }

  Future<void> _removeBackground(SettingsController settings) async {
    await settings.removeBackgroundImage();
    if (mounted) _toast('已移除背景图');
  }

  Future<void> _refreshMonet(SettingsController settings) async {
    if (!settings.hasBackgroundImage) {
      _toast('请先选择一张背景图');
      return;
    }
    final ok = await settings.refreshMonet();
    if (!mounted) return;
    _toast(ok ? '已从背景图重新取色' : '未能从背景图中提取主题色');
  }

  Future<void> _selectSource(SettingsController settings, DynamicSchemesScope dynamicScope, ColorSource source) async {
    if (source == settings.colorSource) return;
    switch (source) {
      case ColorSource.dynamic:
        if (!dynamicScope.supported) {
          _toast('当前设备不支持系统动态取色（需要 Android 12 及以上）');
          return;
        }
        await settings.setColorSource(source);
      case ColorSource.monet:
        if (!settings.hasBackgroundImage) {
          _toast('请先选择一张背景图，Monet 会从图中提取主题色');
          return;
        }
        if (!settings.hasMonet) {
          final ok = await settings.refreshMonet();
          if (!mounted) return;
          if (!ok) {
            _toast('未能从背景图中提取主题色');
            return;
          }
        }
        await settings.setColorSource(source);
      case ColorSource.preset:
        await settings.setColorSource(source);
    }
  }

  Future<void> _confirmReset(SettingsController settings) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: appModalBarrierColor(context),
      builder: (ctx) => AlertDialog(
        icon: const SymIcon(Symbols.restart_alt_rounded, size: 28),
        title: const Text('恢复默认外观？'),
        content: const Text('会移除背景图，并恢复预设配色、默认模糊与深色模式跟随系统。'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('恢复')),
        ],
      ),
    );
    if (ok == true) {
      await settings.resetAppearance();
      if (mounted) _toast('已恢复默认外观');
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
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 126 + MediaQuery.viewPaddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeader(
                title: '外观与主题',
                subtitle: '背景图、高斯模糊与 Monet 取色',
                trailing: IconButton.filledTonal(
                  onPressed: () => _confirmReset(settings),
                  icon: const SymIcon(Symbols.restart_alt_rounded, size: 22),
                  tooltip: '恢复默认外观',
                ),
              ),
              const SizedBox(height: 18),
              _buildPreviewCard(settings, theme, scheme),
              const SizedBox(height: 24),
              const SectionHeader(title: '背景图', subtitle: '自定义背景与实时高斯模糊'),
              const SizedBox(height: 10),
              _buildBackgroundCard(settings, theme, scheme),
              const SizedBox(height: 24),
              const SectionHeader(title: '主题颜色', subtitle: '从背景图提取 Monet 配色，或选择预设与系统动态色'),
              const SizedBox(height: 10),
              _buildColorCard(settings, dynamicScope, theme, scheme),
              const SizedBox(height: 24),
              const SectionHeader(title: '深色模式', subtitle: '浅色、深色或跟随系统'),
              const SizedBox(height: 10),
              _buildDarkModeCard(settings, theme, scheme),
              const SizedBox(height: 24),
              const SectionHeader(title: '关于', subtitle: '引擎版本与应用信息'),
              const SizedBox(height: 10),
              _buildAboutCard(theme, scheme),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreviewCard(SettingsController settings, ThemeData theme, ColorScheme scheme) {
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
                label: settings.colorSource.label,
                background: scheme.surfaceContainerHigh,
                foreground: scheme.onSurface,
              ),
            ],
          ),
          const Spacer(),
          Text(
            '实时预览',
            style: theme.textTheme.headlineSmallEmphasized!.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '模糊 ${settings.blurSigma.round()} σ · 暗化 ${(settings.dimAmount * 100).round()}% · ${hasBg ? '背景图' : '主题渐变'}',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  '示例按钮',
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  '次要操作',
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
      child: SizedBox(
        height: 200,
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
                        '已应用自定义背景',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '背景图已复制到应用私有目录，模糊与暗化实时渲染',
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
                        '未选择背景图',
                        style: theme.textTheme.titleSmallEmphasized!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('默认使用主题色渐变背景', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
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
                label: Text(hasBg ? '更换图片' : '选择图片'),
              ),
              if (hasBg)
                OutlinedButton.icon(
                  onPressed: processing ? null : () => _removeBackground(settings),
                  icon: const SymIcon(Symbols.delete_rounded, size: 18),
                  label: const Text('移除背景'),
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
                  '正在处理图片并提取主题色…',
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
                        label: '高斯模糊',
                        valueLabel: '${settings.blurSigma.round()} σ',
                        description: '实时模糊背景图，0 为关闭',
                        value: settings.blurSigma,
                        min: 0,
                        max: 40,
                        divisions: 80,
                        onChanged: (v) => settings.previewBlur(v),
                        onChangeEnd: (_) => settings.commitBackgroundEffects(),
                      ),
                      LabeledSlider(
                        label: '暗化遮罩',
                        valueLabel: '${(settings.dimAmount * 100).round()}%',
                        description: '压暗背景，让文字与卡片更清晰',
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
                    '选择背景图后可以调节高斯模糊与暗化。',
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
              const ButtonSegment(value: ColorSource.monet, label: Text('背景取色')),
              const ButtonSegment(value: ColorSource.preset, label: Text('预设色')),
              ButtonSegment(value: ColorSource.dynamic, label: const Text('系统动态'), enabled: dynamicSupported),
            ],
            selected: {effectiveSource},
            onSelectionChanged: (selection) => _selectSource(settings, dynamicScope, selection.first),
            showSelectedIcon: false,
            style: buttonStyle,
          ),
          const SizedBox(height: 10),
          Text(
            effectiveSource.description,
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
                '系统动态取色需要 Android 12 及以上版本。',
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
            const InfoBanner(
              icon: Symbols.auto_awesome_rounded,
              text: '当前配色由系统壁纸动态取色提供（Android 12+ Material You）。选择「背景取色」或「预设色」可自定义风格与对比度。',
            ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Text(
            '配色风格',
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in kSchemeVariants)
                ChoiceChip(
                  label: Text(option.label),
                  selected: settings.schemeVariant == option.variant,
                  onSelected: styleDisabled ? null : (_) => settings.setSchemeVariant(option.variant),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            styleDisabled ? '系统动态取色下，配色风格与对比度由系统决定。' : settings.variantOption.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '对比度',
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Opacity(
            opacity: styleDisabled ? 0.5 : 1,
            child: IgnorePointer(
              ignoring: styleDisabled,
              child: SegmentedButton<double>(
                segments: [
                  for (final option in kContrastOptions) ButtonSegment(value: option.value, label: Text(option.label)),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '预设种子色',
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
                    'Monet 主题色',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    settings.hasMonet
                        ? '种子色 ${hexColor(settings.monetSeed ?? scheme.primary)} · 从背景图自动提取'
                        : '还没有从背景图中提取配色',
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
              label: Text(extracting ? '取色中' : '重新取色'),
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
            text: settings.hasBackgroundImage ? '点击「重新取色」从背景图中提取主题色。' : '先选择一张背景图，Monet 会从图中自动取色。',
          ),
        ],
      ],
    );
  }

  Widget _buildDarkModeCard(SettingsController settings, ThemeData theme, ColorScheme scheme) {
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.system, label: Text('跟随系统')),
          ButtonSegment(value: ThemeMode.light, label: Text('浅色')),
          ButtonSegment(value: ThemeMode.dark, label: Text('深色')),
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

  Widget _buildAboutCard(ThemeData theme, ColorScheme scheme) {
    return M3Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AboutRow(icon: Symbols.grid_view_rounded, label: '应用', value: 'Zstify 1.0.4', theme: theme, scheme: scheme),
          _AboutRow(
            icon: Symbols.compress_rounded,
            label: '压缩引擎',
            value: 'Zstandard ${_zstdVersion ?? '1.6.0'}',
            theme: theme,
            scheme: scheme,
          ),
          _AboutRow(
            icon: Symbols.palette_rounded,
            label: '界面',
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
                  '全部压缩与解压均在本机完成，不联网、不上传文件。',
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
                  showLicensePage(context: context, applicationName: 'Zstify', applicationVersion: '1.0.3'),
              icon: const SymIcon(Symbols.description_rounded, size: 18),
              label: const Text('开源许可'),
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
    required this.selected,
    required this.onTap,
    required this.theme,
    required this.scheme,
  });

  final SeedPreset preset;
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
              preset.name,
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
