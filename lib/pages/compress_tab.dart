import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../core/layout.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/app_scope.dart';
import '../services/native_service.dart';
import '../services/picker.dart';
import '../services/settings_controller.dart';
import '../widgets/compress_sheets.dart';
import '../widgets/m3_card.dart';
import '../widgets/progress_sheet.dart';
import '../widgets/result_sheet.dart';
import '../widgets/speed_banner.dart';
import '../widgets/sym_icon.dart';
import '../widgets/ui_kit.dart';

class CompressTab extends StatefulWidget {
  const CompressTab({super.key, required this.onOpenAppearance});

  final VoidCallback onOpenAppearance;

  @override
  State<CompressTab> createState() => _CompressTabState();
}

class _CompressTabState extends State<CompressTab> {
  final List<PickedItem> _items = [];
  final TextEditingController _outputNameController = TextEditingController();
  CompressOptions _options = const CompressOptions();
  bool _picking = false;
  bool _showAll = false;
  bool _nameEdited = false;

  @override
  void dispose() {
    _outputNameController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _defaultOutputName() {
    if (_items.isEmpty) return '';
    if (_items.length == 1) {
      final item = _items.first;
      return item.isDirectory ? '${item.name}.tar.zst' : '${item.name}.zst';
    }
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp = '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}';
    return 'Zstify_$stamp.tar.zst';
  }

  void _syncOutputName() {
    if (_nameEdited) return;
    _outputNameController.text = _defaultOutputName();
  }

  Future<void> _pickFiles() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picked = await pickFilesSmart(context, multiple: true, title: context.l10n.compressPickFilesTitle);
      if (!mounted) return;
      _addItems(picked);
    } on NativeException catch (e) {
      _toast(localizeNativeError(context.l10n, e.message));
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _pickFolder() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final dir = await pickDirectorySmart(context, title: context.l10n.compressPickFolderTitle);
      if (!mounted) return;
      if (dir != null) _addItems([dir]);
    } on NativeException catch (e) {
      _toast(localizeNativeError(context.l10n, e.message));
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _addItems(List<PickedItem> picked) {
    if (picked.isEmpty) return;
    final existing = _items.map((e) => e.uri).toSet();
    final fresh = picked.where((e) => existing.add(e.uri)).toList(growable: false);
    if (fresh.isEmpty) {
      _toast(context.l10n.compressAlreadyListed);
      return;
    }
    setState(() {
      _items.addAll(fresh);
      _syncOutputName();
    });
  }

  void _removeItem(PickedItem item) {
    setState(() {
      _items.removeWhere((e) => e.uri == item.uri);
      if (_items.length <= 6) _showAll = false;
      if (_items.isEmpty) {
        _nameEdited = false;
        _outputNameController.clear();
      } else {
        _syncOutputName();
      }
    });
  }

  void _clearAll() {
    setState(() {
      _items.clear();
      _showAll = false;
      _nameEdited = false;
      _outputNameController.clear();
    });
  }

  Future<void> _chooseOutput() async {
    final settings = AppScope.of(context).settings;
    try {
      final dir = await pickDirectorySmart(context, title: context.l10n.compressPickOutputTitle);
      if (dir == null) return;
      await settings.setOutputTree(uri: dir.uri, name: dir.name);
    } on NativeException catch (e) {
      if (!mounted) return;
      _toast(localizeNativeError(context.l10n, e.message));
    }
  }

  Future<void> _resetOutput() async {
    await AppScope.of(context).settings.setOutputTree();
  }

  Future<void> _openAdvanced() async {
    await showCompressAdvancedSheet(
      context,
      options: _options,
      onChanged: (next) {
        if (!mounted) return;
        setState(() => _options = next);
      },
    );
  }

  Future<void> _startCompression() async {
    if (_items.isEmpty) return;
    final scope = AppScope.of(context);
    if (scope.task.active) {
      _toast(context.l10n.compressBusy);
      return;
    }
    final settings = scope.settings;
    final task = scope.task;
    final history = scope.history;
    final options = _options;
    final uris = _items.map((e) => e.uri).toList(growable: false);
    final typed = _outputNameController.text.trim();
    final outputName = typed.isEmpty ? _defaultOutputName() : typed;
    final taskFuture = task.compress(
      inputUris: uris,
      options: options,
      outputTreeUri: settings.outputTreeUri,
      outputName: outputName,
    );
    final sheetFuture = showTaskProgressSheet(context, task);
    try {
      final result = await taskFuture;
      await sheetFuture;
      if (!mounted) return;
      await history.addCompressionResult(result, options);
      if (!mounted) return;
      await showCompressResultSheet(context, result);
    } on NativeException catch (e) {
      await sheetFuture;
      if (!mounted) return;
      final l10n = context.l10n;
      _toast(e.isCancelled ? l10n.compressCancelled : localizeNativeError(l10n, e.message));
    } catch (e) {
      await sheetFuture;
      if (!mounted) return;
      _toast(context.l10n.compressFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = AppScope.of(context).settings;
    final task = AppScope.of(context).task;
    final l10n = context.l10n;
    final hasAction = _items.isNotEmpty;
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, scrollBottomPadding(context, hasPinnedAction: hasAction)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeader(
                title: 'Zstify',
                subtitle: l10n.compressSubtitle,
                leading: IconBadge(
                  icon: Symbols.compress_rounded,
                  size: 46,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
                trailing: IconButton.filledTonal(
                  onPressed: widget.onOpenAppearance,
                  icon: const SymIcon(Symbols.palette_rounded, size: 22),
                  tooltip: l10n.commonAppearanceTooltip,
                ),
              ),
              const SizedBox(height: 18),
              const SpeedAccessBanner(),
              M3Card(
                padding: const EdgeInsets.all(20),
                child: _items.isEmpty ? _buildEmptyQueue(theme, scheme) : _buildQueueList(theme, scheme),
              ),
              const SizedBox(height: 14),
              _buildLevelCard(theme, scheme),
              const SizedBox(height: 14),
              _buildOptionsCard(theme, scheme, settings),
              const SizedBox(height: 18),
              _buildPrivacyNote(theme, scheme),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedBuilder(
            animation: task,
            builder: (context, _) {
              return PinnedActionBar(visible: hasAction && !task.active, child: _buildCta(theme));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyQueue(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    return Column(
      children: [
        const SizedBox(height: 6),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(30)),
          alignment: Alignment.center,
          child: SymIcon(Symbols.compress_rounded, size: 42, color: scheme.onPrimaryContainer, fill: 1, weight: 600),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.compressEmptyTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.compressEmptyBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _picking ? null : _pickFiles,
                icon: const SymIcon(Symbols.note_add_rounded, size: 20),
                label: Text(l10n.compressChooseFiles),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _picking ? null : _pickFolder,
                icon: const SymIcon(Symbols.folder_open_rounded, size: 20),
                label: Text(l10n.compressChooseFolder),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQueueList(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final visible = _showAll ? _items : _items.take(6).toList(growable: false);
    final singleFile = _items.length == 1 && !_items.first.isDirectory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.compressQueueTitle,
                style: theme.textTheme.titleMediumEmphasized!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ),
            Text(
              l10n.compressItemCount(_items.length),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
            TextButton(
              onPressed: _clearAll,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: Text(l10n.commonClear),
            ),
          ],
        ),
        const SizedBox(height: 2),
        for (final item in visible) _buildItemRow(item, theme, scheme),
        if (_items.length > 6)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showAll = !_showAll),
              icon: SymIcon(_showAll ? Symbols.expand_less_rounded : Symbols.expand_more_rounded, size: 18),
              label: Text(_showAll ? l10n.compressCollapse : l10n.compressExpandAll(_items.length)),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _picking ? null : _pickFiles,
              icon: const SymIcon(Symbols.note_add_rounded, size: 18),
              label: Text(l10n.compressAddFiles),
            ),
            OutlinedButton.icon(
              onPressed: _picking ? null : _pickFolder,
              icon: const SymIcon(Symbols.folder_open_rounded, size: 18),
              label: Text(l10n.compressAddFolder),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            SymIcon(
              singleFile ? Symbols.description_rounded : Symbols.folder_zip_rounded,
              size: 17,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                singleFile ? l10n.compressSingleFileHint : l10n.compressArchiveHint,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildItemRow(PickedItem item, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CircleIconBadge(
            icon: iconForPicked(item),
            size: 42,
            background: scheme.secondaryContainer,
            foreground: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(
                  item.isDirectory ? l10n.commonFolder : formatBytes(item.size),
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeItem(item),
            icon: const SymIcon(Symbols.close_rounded, size: 20),
            tooltip: l10n.commonRemove,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    return M3Card(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.compressLevelTitle,
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_options.level}',
                style: theme.textTheme.displaySmallEmphasized!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  l10n.levelName(_options.level),
                  style: theme.textTheme.titleMediumEmphasized!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Slider(
            value: _options.level.toDouble().clamp(1, 22),
            min: 1,
            max: 22,
            divisions: 21,
            label: l10n.compressLevelSliderLabel(_options.level),
            onChanged: (v) => setState(() => _options = _options.copyWith(level: v.round())),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in kLevelPresets)
                ChoiceChip(
                  avatar: SymIcon(preset.icon, size: 17),
                  label: Text(l10n.levelPresetName(preset.level)),
                  selected: _options.level == preset.level,
                  onSelected: (_) => setState(() => _options = _options.copyWith(level: preset.level)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.compressLevelHint,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          if (_options.isHighLevel) ...[
            const SizedBox(height: 10),
            InfoBanner(
              icon: Symbols.warning_rounded,
              text: l10n.compressHighLevelWarning,
              background: scheme.errorContainer,
              foreground: scheme.onErrorContainer,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionsCard(ThemeData theme, ColorScheme scheme, SettingsController settings) {
    final l10n = context.l10n;
    return M3Card(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.compressOptionsTitle,
                  style: theme.textTheme.titleMediumEmphasized!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _openAdvanced,
                icon: const SymIcon(Symbols.tune_rounded, size: 18),
                label: Text(l10n.compressAdvanced),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TonePill(dense: true, icon: Symbols.verified_rounded, label: _options.checksum ? l10n.commonChecksumOn : l10n.commonChecksumOff),
              TonePill(dense: true, icon: Symbols.memory_rounded, label: l10n.advThreadsValue(_options.threads)),
              if (_options.ldm) TonePill(dense: true, icon: Symbols.layers_rounded, label: l10n.commonLdm),
              if (_options.strategy != 0)
                TonePill(dense: true, icon: Symbols.speed_rounded, label: l10n.compressStrategyPill(l10n.strategyName(_options.strategy))),
              if (_options.windowLog > 0)
                TonePill(dense: true, icon: Symbols.aspect_ratio_rounded, label: l10n.compressWindowPill(_options.windowLog)),
              if (_options.hasDictionary) TonePill(dense: true, icon: Symbols.menu_book_rounded, label: l10n.commonDictionary),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _outputNameController,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(labelText: l10n.compressOutputName, prefixIcon: const SymIcon(Symbols.folder_zip_rounded)),
            onChanged: (_) => _nameEdited = true,
          ),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: settings,
            builder: (context, _) {
              return DestinationRow(
                label: l10n.compressSaveTo,
                value: settings.outputDisplayName(l10n),
                onChange: _chooseOutput,
                onReset: settings.outputTreeUri != null ? _resetOutput : null,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCta(ThemeData theme) {
    return FilledButton.icon(
      onPressed: _startCompression,
      icon: const SymIcon(Symbols.compress_rounded, size: 22),
      label: Text(context.l10n.compressStart),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(kPinnedActionHeight),
        shape: const StadiumBorder(),
        textStyle: theme.textTheme.titleMediumEmphasized!.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildPrivacyNote(ThemeData theme, ColorScheme scheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SymIcon(Symbols.lock_rounded, size: 15, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            context.l10n.compressPrivacyNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
