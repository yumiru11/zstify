import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/native_service.dart';
import '../services/picker.dart';
import 'm3_card.dart';
import 'sym_icon.dart';
import 'ui_kit.dart';

// ---------------------------------------------------------------------------
// Advanced compression parameters
// ---------------------------------------------------------------------------

Future<void> showCompressAdvancedSheet(
  BuildContext context, {
  required CompressOptions options,
  required ValueChanged<CompressOptions> onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    barrierColor: appModalBarrierColor(context),
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 380),
      reverseDuration: Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
    builder: (_) => CompressAdvancedSheet(options: options, onChanged: onChanged),
  );
}

class CompressAdvancedSheet extends StatefulWidget {
  const CompressAdvancedSheet({super.key, required this.options, required this.onChanged});

  final CompressOptions options;
  final ValueChanged<CompressOptions> onChanged;

  @override
  State<CompressAdvancedSheet> createState() => _CompressAdvancedSheetState();
}

class _CompressAdvancedSheetState extends State<CompressAdvancedSheet> {
  late CompressOptions _options = widget.options;
  bool _pickingDictionary = false;

  void _update(CompressOptions next) {
    setState(() => _options = next);
    widget.onChanged(next);
  }

  void _reset() {
    final next = const CompressOptions().copyWith(
      dictionaryUri: _options.dictionaryUri,
      dictionaryName: _options.dictionaryName,
    );
    _update(next);
  }

  Future<void> _pickDictionary() async {
    if (_pickingDictionary) return;
    setState(() => _pickingDictionary = true);
    try {
      final picked = await pickFilesSmart(context, multiple: false, title: context.l10n.extractPickDictionaryTitle);
      if (!mounted) return;
      if (picked.isNotEmpty) {
        final item = picked.first;
        _update(_options.copyWith(dictionaryUri: item.uri, dictionaryName: item.name));
      }
    } on NativeException catch (e) {
      if (!mounted) return;
      _toast(context, localizeNativeError(context.l10n, e.message));
    } finally {
      if (mounted) setState(() => _pickingDictionary = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final strategyValue = kStrategies.any((s) => s.value == _options.strategy) ? _options.strategy : 0;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.9,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 2, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.advTitle,
                        style: theme.textTheme.titleLargeEmphasized!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.advSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                TextButton(onPressed: _reset, child: Text(l10n.advReset)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                _GroupCard(
                  title: l10n.advGroupBasic,
                  icon: Symbols.tune_rounded,
                  children: [
                    _SwitchRow(
                      title: l10n.advChecksum,
                      subtitle: l10n.advChecksumDesc,
                      value: _options.checksum,
                      onChanged: (v) => _update(_options.copyWith(checksum: v)),
                    ),
                    LabeledSlider(
                      label: l10n.advThreads,
                      valueLabel: _options.threads <= 1 ? l10n.advThreadsSingle : l10n.advThreadsValue(_options.threads),
                      description: l10n.advThreadsDesc,
                      value: _options.threads.toDouble(),
                      min: 1,
                      max: 8,
                      divisions: 7,
                      onChanged: (v) => _update(_options.copyWith(threads: v.round())),
                    ),
                    _SwitchRow(
                      title: l10n.advIncludeHidden,
                      subtitle: l10n.advIncludeHiddenDesc,
                      value: _options.includeHidden,
                      onChanged: (v) => _update(_options.copyWith(includeHidden: v)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _GroupCard(
                  title: l10n.advGroupLdm,
                  icon: Symbols.layers_rounded,
                  children: [
                    _SwitchRow(
                      title: l10n.advLdmEnable,
                      subtitle: l10n.advLdmEnableDesc,
                      value: _options.ldm,
                      onChanged: (v) => _update(_options.copyWith(ldm: v)),
                    ),
                    if (_options.ldm)
                      LabeledSlider(
                        label: l10n.advLdmWindowLog,
                        valueLabel: l10n.advWindowValue(_options.ldmWindowLog, formatBytes(1 << _options.ldmWindowLog)),
                        description: l10n.advLdmWindowDesc,
                        value: _options.ldmWindowLog.toDouble(),
                        min: 20,
                        max: 27,
                        divisions: 7,
                        onChanged: (v) => _update(_options.copyWith(ldmWindowLog: v.round())),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                _GroupCard(
                  title: l10n.advGroupWindow,
                  icon: Symbols.aspect_ratio_rounded,
                  children: [
                    _OptionalSlider(
                      title: l10n.advWindowLog,
                      description: l10n.advWindowLogDesc,
                      value: _options.windowLog,
                      onDefaultValue: 20,
                      min: 10,
                      max: 27,
                      labelBuilder: (v) => l10n.advWindowValue(v, formatBytes(1 << v)),
                      onChanged: (v) => _update(_options.copyWith(windowLog: v)),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.advStrategy,
                            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          DropdownMenu<int>(
                            key: ValueKey<int>(_options.strategy),
                            initialSelection: _options.strategy,
                            requestFocusOnTap: false,
                            expandedInsets: EdgeInsets.zero,
                            leadingIcon: const SymIcon(Symbols.speed_rounded, size: 20),
                            label: Text(l10n.advMatchStrategy),
                            dropdownMenuEntries: [
                              for (final option in kStrategies)
                                DropdownMenuEntry<int>(value: option.value, label: l10n.strategyName(option.value)),
                            ],
                            onSelected: (value) {
                              if (value == null) return;
                              _update(_options.copyWith(strategy: value));
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.strategyDesc(strategyValue),
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                M3Card(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: theme.copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      shape: const Border(),
                      collapsedShape: const Border(),
                      backgroundColor: Colors.transparent,
                      collapsedBackgroundColor: Colors.transparent,
                      leading: SymIcon(Symbols.data_object_rounded, size: 20, color: scheme.primary, fill: 1),
                      title: Text(
                        l10n.advExpert,
                        style: theme.textTheme.titleSmallEmphasized!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      subtitle: Text(
                        l10n.advExpertSub,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      children: [
                        _OptionalSlider(
                          title: l10n.advHashLog,
                          description: l10n.advHashLogDesc,
                          value: _options.hashLog,
                          onDefaultValue: 20,
                          min: 6,
                          max: 30,
                          onChanged: (v) => _update(_options.copyWith(hashLog: v)),
                        ),
                        _OptionalSlider(
                          title: l10n.advChainLog,
                          description: l10n.advChainLogDesc,
                          value: _options.chainLog,
                          onDefaultValue: 20,
                          min: 6,
                          max: 30,
                          onChanged: (v) => _update(_options.copyWith(chainLog: v)),
                        ),
                        _OptionalSlider(
                          title: l10n.advSearchLog,
                          description: l10n.advSearchLogDesc,
                          value: _options.searchLog,
                          onDefaultValue: 6,
                          min: 1,
                          max: 30,
                          onChanged: (v) => _update(_options.copyWith(searchLog: v)),
                        ),
                        _OptionalSlider(
                          title: l10n.advMinMatch,
                          description: l10n.advMinMatchDesc,
                          value: _options.minMatch,
                          onDefaultValue: 4,
                          min: 3,
                          max: 7,
                          onChanged: (v) => _update(_options.copyWith(minMatch: v)),
                        ),
                        _OptionalSlider(
                          title: l10n.advTargetLength,
                          description: l10n.advTargetLengthDesc,
                          value: _options.targetLength,
                          onDefaultValue: 64,
                          min: 8,
                          max: 1032,
                          step: 8,
                          labelBuilder: (v) => l10n.advTargetLengthValue(v),
                          onChanged: (v) => _update(_options.copyWith(targetLength: v)),
                        ),
                        const SizedBox(height: 4),
                        InfoBanner(
                          icon: Symbols.info_rounded,
                          text: l10n.advExpertNote,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                M3Card(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconBadge(
                        icon: Symbols.menu_book_rounded,
                        size: 44,
                        background: scheme.secondaryContainer,
                        foreground: scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.advDictTitle,
                              style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _options.hasDictionary ? (_options.dictionaryName ?? l10n.extractDictionarySelected) : l10n.advDictNone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      if (_options.hasDictionary)
                        IconButton(
                          onPressed: () => _update(_options.copyWith(clearDictionary: true)),
                          icon: const SymIcon(Symbols.close_rounded, size: 20),
                          tooltip: l10n.extractRemoveDictionary,
                        ),
                      TextButton(
                        onPressed: _pickingDictionary ? null : _pickDictionary,
                        child: Text(_options.hasDictionary ? l10n.commonChange : l10n.commonSelect),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.advDictNote,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 14 + MediaQuery.viewPaddingOf(context).bottom),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const SymIcon(Symbols.check_rounded, size: 20),
                label: Text(l10n.commonDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.title, required this.icon, required this.children});

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return M3Card(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SymIcon(icon, size: 18, color: scheme.primary, fill: 1),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmallEmphasized!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...children,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _OptionalSlider extends StatelessWidget {
  const _OptionalSlider({
    required this.title,
    required this.description,
    required this.value,
    required this.onDefaultValue,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.labelBuilder,
  });

  final String title;
  final String description;
  final int value; // 0 = automatic
  final int onDefaultValue;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;
  final String Function(int value)? labelBuilder;

  String _label(int v) => labelBuilder?.call(v) ?? '$v';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = value > 0;
    final clamped = enabled ? value.clamp(min, max).toInt() : onDefaultValue;
    final divisions = step > 1 ? ((max - min) / step).round() : (max - min);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              description,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
            ),
          ),
          value: enabled,
          onChanged: (on) => onChanged(on ? onDefaultValue : 0),
        ),
        if (enabled)
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 2, bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Slider(
                    value: clamped.toDouble(),
                    min: min.toDouble(),
                    max: max.toDouble(),
                    divisions: divisions > 0 ? divisions : null,
                    label: _label(clamped),
                    onChanged: (v) {
                      final stepped = step > 1 ? (min + ((v - min) / step).round() * step).clamp(min, max).toInt() : v.round();
                      onChanged(stepped);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(minWidth: 64),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _label(clamped),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

void _toast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
