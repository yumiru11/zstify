import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
import '../pages/archive_preview_page.dart';
import '../services/native_service.dart';
import '../theme/app_theme.dart';
import 'm3_card.dart';
import 'sym_icon.dart';
import 'ui_kit.dart';

Future<void> showCompressResultSheet(BuildContext context, Map<String, dynamic> result) {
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
    builder: (_) => CompressResultSheet(result: result),
  );
}

class CompressResultSheet extends StatelessWidget {
  const CompressResultSheet({super.key, required this.result});
  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final inputBytes = (result['inputBytes'] as num?)?.toInt() ?? 0;
    final outputBytes = (result['outputBytes'] as num?)?.toInt() ?? 0;
    final savedPercent = (result['savedPercent'] as num?)?.toDouble() ?? 0;
    final ratio = (result['ratio'] as num?)?.toDouble() ?? 0;
    final elapsedMs = (result['elapsedMs'] as num?)?.toInt() ?? 0;
    final speed = (result['speedBps'] as num?)?.toDouble() ?? 0;
    final name = result['name'] as String? ?? l10n.previewFallbackArchive;
    final displayPath = l10n.nativePath(result['displayPath'] as String? ?? '');
    final outputUri = result['outputUri'] as String? ?? '';
    final archiveType = result['archiveType'] as String? ?? 'zst';
    final level = (result['level'] as num?)?.toInt() ?? 3;
    final threads = (result['threads'] as num?)?.toInt() ?? 1;
    final checksum = result['checksum'] as bool? ?? true;
    final ldm = result['ldm'] as bool? ?? false;
    final hasDict = result['hasDictionary'] as bool? ?? false;
    final fileCount = (result['fileCount'] as num?)?.toInt() ?? 0;
    final dirCount = (result['dirCount'] as num?)?.toInt() ?? 0;
    final increased = savedPercent < 0;
    final isTar = archiveType == 'tar.zst';

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.viewPaddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: Symbols.check_rounded,
                  size: 60,
                  radius: 20,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.resultCompressDone,
                        style: theme.textTheme.headlineSmallEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            M3Card(
              tone: CardTone.primary,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.historyMetricRatio,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onPrimaryContainer.withValues(alpha: 0.78),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatRatio(ratio),
                              style: theme.textTheme.displaySmallEmphasized!.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: scheme.onPrimaryContainer.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          increased ? l10n.resultGrew(formatPercent(savedPercent.abs())) : l10n.resultSaved(formatPercent(savedPercent)),
                          style: theme.textTheme.titleSmallEmphasized!.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SizeBars(
                    inputBytes: inputBytes,
                    outputBytes: outputBytes,
                    foreground: scheme.onPrimaryContainer,
                    accent: scheme.onPrimaryContainer.withValues(alpha: 0.52),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            M3Card(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _MetricTile(label: l10n.resultOriginalSize, value: formatBytes(inputBytes), icon: Symbols.inventory_2_rounded)),
                      Expanded(child: _MetricTile(label: l10n.resultCompressed, value: formatBytes(outputBytes), icon: Symbols.compress_rounded)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  ),
                  Row(
                    children: [
                      Expanded(child: _MetricTile(label: l10n.resultElapsed, value: formatDuration(elapsedMs, l10n), icon: Symbols.timer_rounded)),
                      Expanded(child: _MetricTile(label: l10n.resultAvgSpeed, value: formatSpeed(speed), icon: Symbols.speed_rounded)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            M3Card(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.resultArchiveInfo,
                    style: theme.textTheme.titleSmallEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TonePill(label: isTar ? 'TAR + Zstandard' : l10n.previewZstdSingle, icon: Symbols.folder_zip_rounded, dense: true),
                      TonePill(label: l10n.resultLevel(level), icon: Symbols.tune_rounded, dense: true, background: scheme.tertiaryContainer, foreground: scheme.onTertiaryContainer),
                      TonePill(label: checksum ? l10n.commonChecksumOn : l10n.commonChecksumOff, icon: Symbols.verified_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                      TonePill(label: l10n.advThreadsValue(threads), icon: Symbols.memory_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                      if (ldm) TonePill(label: l10n.commonLdm, icon: Symbols.layers_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                      if (hasDict) TonePill(label: l10n.commonDictionary, icon: Symbols.menu_book_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                      if (isTar) TonePill(label: l10n.resultFilesDirs(fileCount, dirCount), dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                      if (!isTar) TonePill(label: l10n.resultSingleFrame, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: paletteFill(context),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        SymIcon(Symbols.folder_rounded, size: 20, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.resultSavedLocation, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                displayPath,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w600, height: 1.35),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.historyCopyPath,
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: displayPath));
                            if (context.mounted) _toast(context, l10n.resultCopiedPath);
                          },
                          icon: const SymIcon(Symbols.content_copy_rounded, size: 19),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: outputUri.isEmpty
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => ArchivePreviewPage(uri: outputUri, title: name)),
                            );
                          },
                    icon: const SymIcon(Symbols.visibility_rounded, size: 20),
                    label: Text(l10n.historyPreviewArchive),
                    style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size.fromHeight(54))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: outputUri.isEmpty
                        ? null
                        : () async {
                            final ok = await NativeService.instance.shareFile(uri: outputUri, mime: mimeFromName(name), title: l10n.historyShareTitle(name));
                            if (!ok && context.mounted) _toast(context, l10n.previewNoShareApp);
                          },
                    icon: const SymIcon(Symbols.share_rounded, size: 20),
                    label: Text(l10n.commonShare),
                    style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size.fromHeight(54))),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonDone),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showExtractResultSheet(BuildContext context, Map<String, dynamic> result) {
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
    builder: (_) => ExtractResultSheet(result: result),
  );
}

class ExtractResultSheet extends StatelessWidget {
  const ExtractResultSheet({super.key, required this.result});
  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final rawOutputs = result['outputs'] as List<Object?>? ?? const [];
    final outputs = rawOutputs.whereType<Map<Object?, Object?>>().toList(growable: false);
    final files = (result['filesExtracted'] as num?)?.toInt() ?? 0;
    final bytes = (result['bytesExtracted'] as num?)?.toInt() ?? 0;
    final compressed = (result['compressedBytes'] as num?)?.toInt() ?? 0;
    final elapsed = (result['elapsedMs'] as num?)?.toInt() ?? 0;
    final archives = (result['archivesExtracted'] as num?)?.toInt() ?? 0;
    final skippedArchives = (result['skippedArchives'] as num?)?.toInt() ?? 0;
    final skippedEntries = (result['skippedEntries'] as num?)?.toInt() ?? 0;
    final firstPath = outputs.isNotEmpty ? l10n.nativePath(outputs.first['displayPath'] as String? ?? '') : '';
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
                  icon: Symbols.folder_open_rounded,
                  size: 60,
                  radius: 20,
                  background: scheme.tertiaryContainer,
                  foreground: scheme.onTertiaryContainer,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.resultExtractDone,
                        style: theme.textTheme.headlineSmallEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        firstPath.isEmpty ? l10n.resultFilesExtracted : l10n.resultExtractedTo(firstPath),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            M3Card(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _MetricTile(label: l10n.resultExtractedFiles, value: l10n.resultFilesCount(files), icon: Symbols.description_rounded)),
                      Expanded(child: _MetricTile(label: l10n.resultExtractedSize, value: formatBytes(bytes), icon: Symbols.inventory_2_rounded)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  ),
                  Row(
                    children: [
                      Expanded(child: _MetricTile(label: l10n.resultArchiveSize, value: formatBytes(compressed), icon: Symbols.folder_zip_rounded)),
                      Expanded(child: _MetricTile(label: l10n.resultElapsed, value: formatDuration(elapsed, l10n), icon: Symbols.timer_rounded)),
                    ],
                  ),
                ],
              ),
            ),
            if (skippedArchives > 0 || skippedEntries > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    SymIcon(Symbols.info_rounded, size: 20, color: scheme.onTertiaryContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        [
                          if (skippedArchives > 0) l10n.resultSkippedArchives(skippedArchives),
                          if (skippedEntries > 0) l10n.resultSkippedEntries(skippedEntries),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onTertiaryContainer, fontWeight: FontWeight.w600, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (outputs.isNotEmpty) ...[
              const SizedBox(height: 18),
              SectionHeader(title: l10n.resultOutputs, subtitle: l10n.resultOutputsSub(archives, outputs.length)),
              const SizedBox(height: 10),
              ...outputs.map((o) {
                final name = o['name'] as String? ?? l10n.resultOutputFallback;
                final path = l10n.nativePath(o['displayPath'] as String? ?? '');
                final isDir = o['isDirectory'] as bool? ?? false;
                final uri = o['uri'] as String? ?? '';
                final outBytes = (o['bytes'] as num?)?.toInt() ?? 0;
                final outFiles = (o['files'] as num?)?.toInt() ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: M3Card(
                    padding: const EdgeInsets.all(14),
                    radius: 22,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isDir ? scheme.secondaryContainer : scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: SymIcon(
                            isDir ? Symbols.folder_rounded : Symbols.description_rounded,
                            size: 23,
                            color: isDir ? scheme.onSecondaryContainer : scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmallEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
                              const SizedBox(height: 2),
                              Text(
                                isDir ? l10n.resultOutputDirMeta(outFiles, formatBytes(outBytes), path) : '${formatBytes(outBytes)} · $path',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
                              ),
                            ],
                          ),
                        ),
                        if (!isDir && uri.isNotEmpty) ...[
                          IconButton(
                            tooltip: l10n.commonOpen,
                            onPressed: () async {
                              final ok = await NativeService.instance.openFile(uri: uri, mime: mimeFromName(name));
                              if (!ok && context.mounted) _toast(context, l10n.historyNoAppOpen);
                            },
                            icon: const SymIcon(Symbols.open_in_new_rounded, size: 20),
                          ),
                          IconButton(
                            tooltip: l10n.commonShare,
                            onPressed: () async {
                              final ok = await NativeService.instance.shareFile(uri: uri, mime: mimeFromName(name), title: l10n.historyShareTitle(name));
                              if (!ok && context.mounted) _toast(context, l10n.previewNoShareApp);
                            },
                            icon: const SymIcon(Symbols.share_rounded, size: 20),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size.fromHeight(54))),
              child: Text(l10n.commonDone),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(14),
          ),
          child: SymIcon(icon, size: 19, color: scheme.onSecondaryContainer),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMediumEmphasized!.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SizeBars extends StatelessWidget {
  const _SizeBars({required this.inputBytes, required this.outputBytes, required this.foreground, required this.accent});
  final int inputBytes;
  final int outputBytes;
  final Color foreground;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final fraction = inputBytes <= 0 ? 0.0 : (outputBytes / inputBytes).clamp(0.04, 1.0);
    final l10n = context.l10n;
    return Column(
      children: [
        _bar(context, l10n.resultOriginal, inputBytes, 1.0, accent),
        const SizedBox(height: 10),
        _bar(context, l10n.resultCompressed, outputBytes, fraction, foreground),
      ],
    );
  }

  Widget _bar(BuildContext context, String label, int bytes, double fraction, Color color) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 46,
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 12,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: color.withValues(alpha: 0.18)),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 70,
          child: Text(
            formatBytes(bytes),
            textAlign: TextAlign.right,
            style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

Color paletteFill(BuildContext context) {
  return AppPalette.of(context).inputFill;
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
