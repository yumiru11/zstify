import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../core/layout.dart';
import '../models/models.dart';
import '../services/app_scope.dart';
import '../services/native_service.dart';
import '../services/picker.dart';
import '../services/settings_controller.dart';
import '../widgets/m3_card.dart';
import '../widgets/progress_sheet.dart';
import '../widgets/result_sheet.dart';
import '../widgets/speed_banner.dart';
import '../widgets/sym_icon.dart';
import '../widgets/ui_kit.dart';
import 'archive_preview_page.dart';

class ExtractTab extends StatefulWidget {
  const ExtractTab({super.key, required this.onOpenAppearance});

  final VoidCallback onOpenAppearance;

  @override
  State<ExtractTab> createState() => _ExtractTabState();
}

class _ExtractTabState extends State<ExtractTab> {
  final List<PickedItem> _archives = [];
  ExtractOptions _options = const ExtractOptions();
  bool _picking = false;

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickArchives() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picked = await pickFilesSmart(context, multiple: true, title: '选择归档');
      if (!mounted) return;
      if (picked.isEmpty) return;
      final existing = _archives.map((e) => e.uri).toSet();
      final fresh = picked.where((e) => existing.add(e.uri)).toList(growable: false);
      if (fresh.isEmpty) {
        _toast('这些归档已经在列表中了');
        return;
      }
      setState(() => _archives.addAll(fresh));
    } on NativeException catch (e) {
      _toast(e.message);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _removeArchive(PickedItem item) {
    setState(() => _archives.removeWhere((e) => e.uri == item.uri));
  }

  void _clearAll() {
    setState(() => _archives.clear());
  }

  Future<void> _pickDictionary() async {
    try {
      final picked = await pickFilesSmart(context, multiple: false, title: '选择字典');
      if (!mounted) return;
      if (picked.isEmpty) return;
      final item = picked.first;
      setState(() => _options = _options.copyWith(dictionaryUri: item.uri, dictionaryName: item.name));
    } on NativeException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _chooseOutput() async {
    final settings = AppScope.of(context).settings;
    try {
      final dir = await pickDirectorySmart(context, title: '选择解压位置');
      if (dir == null) return;
      await settings.setOutputTree(uri: dir.uri, name: dir.name);
    } on NativeException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _resetOutput() async {
    await AppScope.of(context).settings.setOutputTree();
  }

  void _openPreview(PickedItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArchivePreviewPage(uri: item.uri, title: item.name),
      ),
    );
  }

  Future<void> _startExtract() async {
    if (_archives.isEmpty) return;
    final scope = AppScope.of(context);
    if (scope.task.active) {
      _toast('已有任务正在进行，请稍候');
      return;
    }
    final task = scope.task;
    final history = scope.history;
    final options = _options;
    final taskFuture = task.extract(
      archiveUris: _archives.map((e) => e.uri).toList(growable: false),
      options: options,
      outputTreeUri: scope.settings.outputTreeUri,
    );
    final sheetFuture = showTaskProgressSheet(context, task);
    try {
      final result = await taskFuture;
      await sheetFuture;
      if (!mounted) return;
      await history.addExtractionResult(result, options);
      if (!mounted) return;
      await showExtractResultSheet(context, result);
    } on NativeException catch (e) {
      await sheetFuture;
      if (!mounted) return;
      _toast(e.isCancelled ? '已取消解压' : e.message);
    } catch (e) {
      await sheetFuture;
      if (!mounted) return;
      _toast('解压失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = AppScope.of(context).settings;
    final task = AppScope.of(context).task;
    final hasAction = _archives.isNotEmpty;
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, scrollBottomPadding(context, hasPinnedAction: hasAction)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeader(
                title: '解压归档',
                subtitle: 'Zstandard 单文件与 TAR 归档',
                trailing: IconButton.filledTonal(
                  onPressed: widget.onOpenAppearance,
                  icon: const SymIcon(Symbols.palette_rounded, size: 22),
                  tooltip: '外观与主题',
                ),
              ),
              const SizedBox(height: 16),
              const SpeedAccessBanner(),
              M3Card(
                padding: const EdgeInsets.all(20),
                child: _archives.isEmpty ? _buildEmptyQueue(theme, scheme) : _buildArchiveList(theme, scheme),
              ),
              const SizedBox(height: 14),
              _buildOptionsCard(theme, scheme, settings),
              const SizedBox(height: 12),
              _buildSafetyNote(theme, scheme),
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
    return Column(
      children: [
        const SizedBox(height: 6),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(30)),
          alignment: Alignment.center,
          child: SymIcon(Symbols.folder_zip_rounded, size: 42, color: scheme.onTertiaryContainer, fill: 1, weight: 600),
        ),
        const SizedBox(height: 16),
        Text(
          '打开 .zst 或 .tar.zst 归档',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
        ),
        const SizedBox(height: 6),
        Text(
          '支持 .zst 与 .tar.zst，可一次解压多个',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: _picking ? null : _pickArchives,
            icon: const SymIcon(Symbols.folder_zip_rounded, size: 20),
            label: const Text('选择归档'),
          ),
        ),
      ],
    );
  }

  Widget _buildArchiveList(ThemeData theme, ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '待解压归档',
                style: theme.textTheme.titleMediumEmphasized!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ),
            Text(
              '${_archives.length} 个',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
            TextButton(
              onPressed: _clearAll,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: const Text('清空'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final item in _archives) _buildArchiveRow(item, theme, scheme),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _picking ? null : _pickArchives,
            icon: const SymIcon(Symbols.note_add_rounded, size: 18),
            label: const Text('添加归档'),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: SymIcon(Symbols.info_rounded, size: 16, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '轻点归档可查看归档结构、文件内容与解压预览',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildArchiveRow(PickedItem item, ThemeData theme, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openPreview(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                CircleIconBadge(
                  icon: Symbols.folder_zip_rounded,
                  size: 44,
                  background: scheme.tertiaryContainer,
                  foreground: scheme.onTertiaryContainer,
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
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        formatBytes(item.size),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                SymIcon(Symbols.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                IconButton(
                  onPressed: () => _removeArchive(item),
                  icon: const SymIcon(Symbols.close_rounded, size: 20),
                  tooltip: '移除',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsCard(ThemeData theme, ColorScheme scheme, SettingsController settings) {
    return M3Card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '解压选项',
            style: theme.textTheme.titleMediumEmphasized!.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '同名文件处理',
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in kConflictOptions)
                ChoiceChip(
                  avatar: SymIcon(option.icon, size: 17),
                  label: Text(option.label),
                  selected: _options.conflict == option.value,
                  onSelected: (_) => setState(() => _options = _options.copyWith(conflict: option.value)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _options.conflictOption.description,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleIconBadge(
                icon: Symbols.menu_book_rounded,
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
                      '解压字典',
                      style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _options.hasDictionary ? (_options.dictionaryName ?? '已选择字典') : '未使用字典（字典压缩的归档需要）',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (_options.hasDictionary)
                IconButton(
                  onPressed: () => setState(() => _options = _options.copyWith(clearDictionary: true)),
                  icon: const SymIcon(Symbols.close_rounded, size: 20),
                  tooltip: '移除字典',
                ),
              TextButton(onPressed: _pickDictionary, child: Text(_options.hasDictionary ? '更换' : '选择')),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: settings,
            builder: (context, _) {
              return DestinationRow(
                label: '解压到',
                value: settings.outputDisplayName,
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
      onPressed: _startExtract,
      icon: const SymIcon(Symbols.unarchive_rounded, size: 22),
      label: const Text('开始解压'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(kPinnedActionHeight),
        shape: const StadiumBorder(),
        textStyle: theme.textTheme.titleMediumEmphasized!.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildSafetyNote(ThemeData theme, ColorScheme scheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SymIcon(Symbols.shield_rounded, size: 15, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text('校验和自动验证，不安全条目会被跳过', style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}
