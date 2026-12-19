import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: appModalBarrierColor(context),
      builder: (ctx) => AlertDialog(
        icon: const SymIcon(Symbols.delete_sweep_rounded, size: 28),
        title: Text(l10n.historyClearTitle),
        content: Text(l10n.historyClearBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l10n.commonClear)),
        ],
      ),
    );
    if (ok == true) await history.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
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
                title: l10n.historyTitle,
                subtitle: l10n.historySubtitle,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entries.isNotEmpty)
                      TextButton(
                        onPressed: () => _confirmClear(history),
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        child: Text(l10n.commonClear),
                      ),
                    IconButton.filledTonal(
                      onPressed: widget.onOpenAppearance,
                      icon: const SymIcon(Symbols.palette_rounded, size: 22),
                      tooltip: l10n.commonAppearanceTooltip,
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
    final l10n = context.l10n;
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
            l10n.historyEmptyTitle,
            style: theme.textTheme.titleMediumEmphasized!.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.historyEmptyBody,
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
    final l10n = context.l10n;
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
                l10n.historyReportTitle,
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
                  label: l10n.historyTotalSaved,
                  value: formatBytes(history.totalSavedBytes),
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: _OverviewStat(
                  label: l10n.historyAvgRatio,
                  value: history.averageRatio > 0 ? formatRatio(history.averageRatio) : '—',
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: _OverviewStat(
                  label: l10n.historyTotalOps,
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
    final l10n = context.l10n;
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
                      l10n.historyRecordTitle(entry),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmallEmphasized!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatShortTime(entry.timestamp, l10n),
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
            l10n.historySummary(entry),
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
                          ? l10n.historySaved(formatPercent(entry.savedPercent))
                          : l10n.historyIncreased(formatPercent(entry.savedPercent.abs())),
                    ),
                    TonePill(dense: true, label: '${formatBytes(entry.inputBytes)} → ${formatBytes(entry.outputBytes)}'),
                  ]
                : [
                    TonePill(dense: true, icon: Symbols.unarchive_rounded, label: l10n.historyExtractedItems(entry.outputCount)),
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
    final l10n = context.l10n;
    final isCompress = entry.isCompress;
    final canPreview = isCompress && entry.uri.isNotEmpty;
    final canShare = entry.uri.isNotEmpty && !entry.isDirectory;
    final canOpen = !isCompress && entry.uri.isNotEmpty && !entry.isDirectory;

    final metrics = <(String, String)>[
      if (isCompress) ...[
        (l10n.historyMetricOriginal, formatBytes(entry.inputBytes)),
        (l10n.historyMetricCompressed, formatBytes(entry.outputBytes)),
        (l10n.historyMetricRatio, formatRatio(entry.effectiveRatio)),
        (
          l10n.historyMetricSaved,
          entry.savedPercent >= 0
              ? formatPercent(entry.savedPercent)
              : l10n.historyIncreased(formatPercent(entry.savedPercent.abs())),
        ),
        (l10n.historyMetricElapsed, formatDuration(entry.elapsedMs, l10n)),
        (l10n.historyMetricArchiveType, entry.archiveType == 'tar.zst' ? 'TAR + Zstandard' : 'Zstandard'),
      ] else ...[
        (l10n.historyMetricArchiveSize, formatBytes(entry.inputBytes)),
        (l10n.historyMetricExtracted, formatBytes(entry.outputBytes)),
        (l10n.historyMetricOutputCount, l10n.historyCountItems(entry.outputCount)),
        (l10n.historyMetricElapsed, formatDuration(entry.elapsedMs, l10n)),
        (l10n.historyMetricResultType, entry.isDirectory ? l10n.commonFolder : l10n.commonFile),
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
                        l10n.historyRecordTitle(entry),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLargeEmphasized!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.historyRecordHeader(
                          isCompress ? l10n.historyRecordCompress : l10n.historyRecordExtract,
                          formatShortTime(entry.timestamp, l10n),
                        ),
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
                          l10n.historySavedLocation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          entry.displayPath.isEmpty ? '—' : l10n.historyRecordPath(entry),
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
                            if (context.mounted) _toast(context, l10n.historyPathCopied);
                          },
                    icon: const SymIcon(Symbols.content_copy_rounded, size: 20),
                    tooltip: l10n.historyCopyPath,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.historySummary(entry),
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
                label: Text(l10n.historyPreviewArchive),
              ),
              const SizedBox(height: 10),
            ],
            if (canShare) ...[
              FilledButton.tonalIcon(
                onPressed: () async {
                  final ok = await NativeService.instance.shareFile(
                    uri: entry.uri,
                    mime: mimeFromName(entry.name),
                    title: l10n.historyShareTitle(entry.name),
                  );
                  if (!ok && context.mounted) _toast(context, l10n.historyCannotShare);
                },
                icon: const SymIcon(Symbols.share_rounded, size: 20),
                label: Text(l10n.historyShareFile),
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
                  if (!ok && context.mounted) _toast(context, l10n.historyNoAppOpen);
                },
                icon: const SymIcon(Symbols.open_in_new_rounded, size: 20),
                label: Text(l10n.historyOpenFile),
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
              label: Text(l10n.historyDeleteRecord),
            ),
          ],
        ),
      ),
    );
  }
}
