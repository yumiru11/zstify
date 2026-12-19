import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../models/models.dart';
import '../services/app_scope.dart';
import '../services/history_controller.dart';
import '../services/native_service.dart';
import '../widgets/m3_card.dart';
import '../widgets/sym_icon.dart';
import '../widgets/ui_kit.dart';
import 'archive_preview_page.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key, required this.onOpenAppearance});

  final VoidCallback onOpenAppearance;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  Future<void> _confirmClear(HistoryController history) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: appModalBarrierColor(context),
      builder: (ctx) => AlertDialog(
        icon: const SymIcon(Symbols.delete_sweep_rounded, size: 28),
        title: const Text('清空全部记录？'),
        content: const Text('这会删除所有压缩与解压记录，不会删除实际文件。'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('清空')),
        ],
      ),
    );
    if (ok == true) await history.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final history = AppScope.of(context).history;
    return AnimatedBuilder(
      animation: history,
      builder: (context, _) {
        final entries = history.entries;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 126 + MediaQuery.viewPaddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabHeader(
                title: '操作记录',
                subtitle: '最近的压缩与解压足迹',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entries.isNotEmpty)
                      TextButton(
                        onPressed: () => _confirmClear(history),
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        child: const Text('清空'),
                      ),
                    IconButton.filledTonal(
                      onPressed: widget.onOpenAppearance,
                      icon: const SymIcon(Symbols.palette_rounded, size: 22),
                      tooltip: '外观与主题',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (entries.isEmpty)
                _buildEmpty(theme, scheme)
              else ...[
                _buildOverview(history, theme, scheme),
                const SizedBox(height: 16),
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildEntryCard(entry, history, theme, scheme),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmpty(ThemeData theme, ColorScheme scheme) {
    return M3Card(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: scheme.secondaryContainer, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SymIcon(Symbols.history_rounded, size: 36, color: scheme.onSecondaryContainer, fill: 1),
          ),
          const SizedBox(height: 18),
          Text(
            '还没有记录',
            style: theme.textTheme.titleMediumEmphasized!.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '完成一次压缩或解压后，会在这里留下足迹',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(HistoryController history, ThemeData theme, ColorScheme scheme) {
    return M3Card(
      tone: CardTone.primary,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SymIcon(Symbols.auto_awesome_rounded, size: 18, color: scheme.onPrimaryContainer, fill: 1),
              const SizedBox(width: 8),
              Text(
                '压缩成绩单',
                style: theme.textTheme.titleMediumEmphasized!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _OverviewStat(
                  label: '累计节省',
                  value: formatBytes(history.totalSavedBytes),
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: _OverviewStat(
                  label: '平均压缩比',
                  value: history.averageRatio > 0 ? formatRatio(history.averageRatio) : '—',
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: _OverviewStat(
                  label: '操作次数',
                  value: '${history.totalOps}',
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(HistoryEntry entry, HistoryController history, ThemeData theme, ColorScheme scheme) {
    final isCompress = entry.isCompress;
    final badgeBg = isCompress ? scheme.primaryContainer : scheme.tertiaryContainer;
    final badgeFg = isCompress ? scheme.onPrimaryContainer : scheme.onTertiaryContainer;
    return M3Card(
      padding: const EdgeInsets.all(16),
      onTap: () => _showDetail(context, entry, history),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleIconBadge(
                icon: isCompress ? Symbols.compress_rounded : Symbols.unarchive_rounded,
                size: 44,
                background: badgeBg,
                foreground: badgeFg,
                fill: 0,
                weight: 500,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmallEmphasized!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatShortTime(entry.timestamp),
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: SymIcon(Symbols.chevron_right_rounded, size: 22, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: isCompress
                ? [
                    TonePill(dense: true, icon: Symbols.compress_rounded, label: formatRatio(entry.effectiveRatio)),
                    TonePill(
                      dense: true,
                      label: entry.savedPercent >= 0
                          ? '节省 ${formatPercent(entry.savedPercent)}'
                          : '增加 ${formatPercent(entry.savedPercent.abs())}',
                    ),
                    TonePill(dense: true, label: '${formatBytes(entry.inputBytes)} → ${formatBytes(entry.outputBytes)}'),
                  ]
                : [
                    TonePill(dense: true, icon: Symbols.unarchive_rounded, label: '解压 ${entry.outputCount} 项'),
                    TonePill(dense: true, label: '${formatBytes(entry.inputBytes)} → ${formatBytes(entry.outputBytes)}'),
                  ],
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, HistoryEntry entry, HistoryController history) {
    showModalBottomSheet<void>(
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
      builder: (_) => _HistoryDetailSheet(entry: entry, history: history),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color.withValues(alpha: 0.72),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMediumEmphasized!.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _HistoryDetailSheet extends StatelessWidget {
  const _HistoryDetailSheet({required this.entry, required this.history});

  final HistoryEntry entry;
  final HistoryController history;

  void _toast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCompress = entry.isCompress;
    final canPreview = isCompress && entry.uri.isNotEmpty;
    final canShare = entry.uri.isNotEmpty && !entry.isDirectory;
    final canOpen = !isCompress && entry.uri.isNotEmpty && !entry.isDirectory;

    final metrics = <(String, String)>[
      if (isCompress) ...[
        ('原始大小', formatBytes(entry.inputBytes)),
        ('压缩后', formatBytes(entry.outputBytes)),
        ('压缩比', formatRatio(entry.effectiveRatio)),
        ('节省空间', entry.savedPercent >= 0 ? formatPercent(entry.savedPercent) : '增加 ${formatPercent(entry.savedPercent.abs())}'),
        ('用时', formatDuration(entry.elapsedMs)),
        ('归档结构', entry.archiveType == 'tar.zst' ? 'TAR + Zstandard' : 'Zstandard'),
      ] else ...[
        ('归档大小', formatBytes(entry.inputBytes)),
        ('解压后', formatBytes(entry.outputBytes)),
        ('输出数量', '${entry.outputCount} 项'),
        ('用时', formatDuration(entry.elapsedMs)),
        ('结果类型', entry.isDirectory ? '文件夹' : '文件'),
      ],
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.viewPaddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: isCompress ? Symbols.compress_rounded : Symbols.unarchive_rounded,
                  size: 56,
                  radius: 18,
                  background: isCompress ? scheme.primaryContainer : scheme.tertiaryContainer,
                  foreground: isCompress ? scheme.onPrimaryContainer : scheme.onTertiaryContainer,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLargeEmphasized!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${isCompress ? '压缩记录' : '解压记录'} · ${formatShortTime(entry.timestamp)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            M3Card(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 14,
                    children: [
                      for (final metric in metrics)
                        SizedBox(
                          width: width,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                metric.$1,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                metric.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmallEmphasized!.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            M3Card(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconBadge(
                    icon: Symbols.folder_open_rounded,
                    size: 42,
                    radius: 14,
                    background: scheme.tertiaryContainer,
                    foreground: scheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '保存位置',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          entry.displayPath.isEmpty ? '—' : entry.displayPath,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: entry.displayPath.isEmpty
                        ? null
                        : () async {
                            await Clipboard.setData(ClipboardData(text: entry.displayPath));
                            if (context.mounted) _toast(context, '路径已复制');
                          },
                    icon: const SymIcon(Symbols.content_copy_rounded, size: 20),
                    tooltip: '复制路径',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                entry.summary,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (canPreview) ...[
              FilledButton.icon(
                onPressed: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  navigator.push(
                    MaterialPageRoute<void>(builder: (_) => ArchivePreviewPage(uri: entry.uri, title: entry.name)),
                  );
                },
                icon: const SymIcon(Symbols.visibility_rounded, size: 20),
                label: const Text('预览归档'),
              ),
              const SizedBox(height: 10),
            ],
            if (canShare) ...[
              FilledButton.tonalIcon(
                onPressed: () async {
                  final ok = await NativeService.instance.shareFile(
                    uri: entry.uri,
                    mime: mimeFromName(entry.name),
                    title: '分享 ${entry.name}',
                  );
                  if (!ok && context.mounted) _toast(context, '无法分享这个文件');
                },
                icon: const SymIcon(Symbols.share_rounded, size: 20),
                label: const Text('分享文件'),
              ),
              const SizedBox(height: 10),
            ],
            if (canOpen) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await NativeService.instance.openFile(
                    uri: entry.uri,
                    mime: mimeFromName(entry.name),
                  );
                  if (!ok && context.mounted) _toast(context, '没有可打开此文件的应用');
                },
                icon: const SymIcon(Symbols.open_in_new_rounded, size: 20),
                label: const Text('打开文件'),
              ),
              const SizedBox(height: 10),
            ],
            TextButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await history.remove(entry.id);
              },
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              icon: const SymIcon(Symbols.delete_rounded, size: 20),
              label: const Text('删除这条记录'),
            ),
          ],
        ),
      ),
    );
  }
}
