import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/native_service.dart';
import '../theme/app_theme.dart';
import '../widgets/m3_card.dart';
import '../widgets/sym_icon.dart';
import '../widgets/ui_kit.dart';

class ArchivePreviewPage extends StatefulWidget {
  const ArchivePreviewPage({super.key, required this.uri, this.title});
  final String uri;
  final String? title;

  @override
  State<ArchivePreviewPage> createState() => _ArchivePreviewPageState();
}

class _ArchivePreviewPageState extends State<ArchivePreviewPage> {
  ArchiveInspection? _inspection;
  EntryPreview? _zstdPreview;
  bool _loading = true;
  bool _previewLoading = false;
  String? _error;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _zstdPreview = null;
    });
    try {
      final inspection = await NativeService.instance.inspectArchive(widget.uri);
      if (!mounted) return;
      setState(() {
        _inspection = inspection;
        _loading = false;
        _previewLoading = !inspection.isTar;
      });
      if (!inspection.isTar) {
        try {
          final preview = await NativeService.instance.previewZstd(widget.uri);
          if (!mounted) return;
          setState(() {
            _zstdPreview = preview;
            _previewLoading = false;
          });
        } catch (e) {
          if (!mounted) return;
          setState(() => _previewLoading = false);
        }
      }
    } on NativeException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = localizeNativeError(context.l10n, e.message);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.previewReadFailed('$e');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final name = _inspection?.name ?? widget.title ?? l10n.previewFallbackArchive;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        toolbarHeight: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton.filledTonal(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const SymIcon(Symbols.arrow_back_rounded, size: 22),
            tooltip: l10n.commonBack,
          ),
        ),
        titleSpacing: 12,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.previewTitle, style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500)),
          ],
        ),
        actions: [
          if (_inspection != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                onPressed: () async {
                  final ok = await NativeService.instance.shareFile(uri: widget.uri, mime: mimeFromName(name), title: l10n.historyShareTitle(name));
                  if (!ok && context.mounted) _toast(context, l10n.previewNoShareApp);
                },
                icon: const SymIcon(Symbols.share_rounded, size: 20),
                tooltip: l10n.previewShare,
              ),
            ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    if (_loading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LoadingIndicator.contained(
                constraints: const BoxConstraints.tightFor(width: 72, height: 72),
                semanticsLabel: l10n.previewReadingSem,
              ),
              const SizedBox(height: 20),
              Text(l10n.previewReading, style: theme.textTheme.titleMediumEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
              const SizedBox(height: 8),
              Text(
                l10n.previewReadingDesc,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
              ),
            ],
          ),
        ),
      );
    }
    if (_error != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
        children: [
          M3Card(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(22)),
                  child: SymIcon(Symbols.error_rounded, size: 32, color: scheme.onErrorContainer),
                ),
                const SizedBox(height: 16),
                Text(l10n.previewCannot, style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.5)),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const SymIcon(Symbols.refresh_rounded, size: 20),
                  label: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final inspection = _inspection!;
    return RefreshIndicator(
      onRefresh: _load,
      child: inspection.isTar ? _buildTar(context, inspection) : _buildPlainZstd(context, inspection),
    );
  }

  Widget _buildPlainZstd(BuildContext context, ArchiveInspection info) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final frame = info.frame;
    final contentSizeText = frame.contentSizeKnown ? formatBytes(frame.contentSize) : l10n.previewContentUnknown;
    final ratio = frame.contentSizeKnown && frame.contentSize > 0 && info.archiveSize > 0 ? frame.contentSize / info.archiveSize : 0.0;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 44),
      children: [
        M3Card(
          tone: CardTone.primary,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(
                    icon: Symbols.folder_zip_rounded,
                    size: 56,
                    radius: 18,
                    background: scheme.onPrimaryContainer.withValues(alpha: 0.12),
                    foreground: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.previewZstdSingle, style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
                        const SizedBox(height: 2),
                        Text(info.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: _HeroStat(label: l10n.previewArchiveSize, value: formatBytes(info.archiveSize), color: scheme.onPrimaryContainer)),
                  Expanded(child: _HeroStat(label: l10n.previewExtractedSize, value: contentSizeText, color: scheme.onPrimaryContainer)),
                  Expanded(child: _HeroStat(label: l10n.previewRatio, value: ratio > 0 ? formatRatio(ratio) : '—', color: scheme.onPrimaryContainer)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeader(title: l10n.previewFrameHeader, subtitle: l10n.previewFrameHeaderSub),
        const SizedBox(height: 10),
        M3Card(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: [
              _InfoRow(label: l10n.previewMagic, value: '28 B5 2F FD', icon: Symbols.fingerprint_rounded),
              _InfoRow(label: l10n.previewContentSize, value: frame.contentSizeKnown ? l10n.previewContentSizeValue(formatBytes(frame.contentSize), '${frame.contentSize}') : l10n.previewNotInHeader, icon: Symbols.data_object_rounded),
              _InfoRow(label: l10n.previewChecksum, value: frame.checksumFlag ? l10n.previewChecksumEnabled : l10n.previewDisabled, icon: Symbols.verified_rounded),
              _InfoRow(label: l10n.previewDictId, value: frame.dictId == 0 ? l10n.previewNoDictionary : '${frame.dictId}', icon: Symbols.menu_book_rounded),
              _InfoRow(label: l10n.previewWindowSize, value: frame.windowSize > 0 ? l10n.previewWindowSizeValue(formatBytes(frame.windowSize), frame.windowLog) : '—', icon: Symbols.grid_view_rounded),
              _InfoRow(label: l10n.previewSingleSegment, value: frame.singleSegment ? l10n.previewYes : l10n.commonNo, icon: Symbols.view_agenda_rounded, last: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeader(title: l10n.previewContentPreview, subtitle: _zstdPreview == null ? l10n.previewContentPreviewSub : l10n.previewContentPreviewSubLive),
        const SizedBox(height: 10),
        M3Card(
          padding: const EdgeInsets.all(16),
          child: _previewLoading
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LoadingIndicator(constraints: const BoxConstraints.tightFor(width: 32, height: 32), semanticsLabel: l10n.previewLoadingSem),
                      const SizedBox(width: 12),
                      Text(l10n.previewExtracting, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    ],
                  ),
                )
              : _zstdPreview == null
                  ? Text(l10n.previewUnavailable, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))
                  : PreviewContentView(preview: _zstdPreview!, maxImageHeight: 280),
        ),
        const SizedBox(height: 16),
        M3Card(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(15)),
                child: SymIcon(Symbols.save_rounded, size: 21, color: scheme.onTertiaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.previewOutputName, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(info.suggestedOutputName, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmallEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTar(BuildContext context, ArchiveInspection info) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty ? info.entries : info.entries.where((e) => e.path.toLowerCase().contains(q)).toList(growable: false);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                M3Card(
                  tone: CardTone.primary,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: Symbols.folder_zip_rounded,
                            size: 56,
                            radius: 18,
                            background: scheme.onPrimaryContainer.withValues(alpha: 0.12),
                            foreground: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.previewTarArchive, style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
                                const SizedBox(height: 2),
                                Text(info.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(child: _HeroStat(label: l10n.previewArchiveShort, value: formatBytes(info.archiveSize), color: scheme.onPrimaryContainer)),
                          Expanded(child: _HeroStat(label: l10n.previewAfterExtract, value: formatBytes(info.totalUncompressed), color: scheme.onPrimaryContainer)),
                          Expanded(child: _HeroStat(label: l10n.previewRatio, value: formatRatio(info.ratio), color: scheme.onPrimaryContainer)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TonePill(label: l10n.previewFileCount(info.fileCount), icon: Symbols.description_rounded, dense: true, background: scheme.secondaryContainer, foreground: scheme.onSecondaryContainer),
                    TonePill(label: l10n.previewDirCount(info.dirCount), icon: Symbols.folder_rounded, dense: true, background: scheme.secondaryContainer, foreground: scheme.onSecondaryContainer),
                    TonePill(label: info.frame.checksumFlag ? l10n.previewChecksumPillOn : l10n.previewChecksumPillOff, icon: Symbols.verified_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                    TonePill(label: info.frame.contentSizeKnown ? l10n.previewFrameSizeKnown : l10n.previewStreamingFrame, icon: Symbols.data_object_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                    if (info.frame.dictId != 0) TonePill(label: l10n.previewDictIdPill(info.frame.dictId), icon: Symbols.menu_book_rounded, dense: true, background: scheme.surfaceContainerHighest, foreground: scheme.onSurfaceVariant),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.previewSearchHint,
                    prefixIcon: SymIcon(Symbols.search_rounded, size: 22, color: scheme.onSurfaceVariant),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const SymIcon(Symbols.close_rounded, size: 20),
                            tooltip: l10n.previewClearSearch,
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        q.isEmpty ? l10n.previewAllEntries(info.entryCount) : l10n.previewMatches(filtered.length),
                        style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(l10n.previewTapFile, style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
                if (info.truncated) ...[
                  const SizedBox(height: 8),
                  _NoticeBanner(
                    icon: Symbols.info_rounded,
                    text: l10n.previewTruncated(info.entryCount),
                  ),
                ],
                if (info.skippedUnsafe > 0) ...[
                  const SizedBox(height: 8),
                  _NoticeBanner(
                    icon: Symbols.shield_rounded,
                    text: l10n.previewUnsafe(info.skippedUnsafe),
                  ),
                ],
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            sliver: SliverToBoxAdapter(
              child: M3Card(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    SymIcon(Symbols.search_off_rounded, size: 40, color: scheme.onSurfaceVariant),
                    const SizedBox(height: 10),
                    Text(q.isEmpty ? l10n.previewEmptyArchive : l10n.previewNoMatch(_query), style: theme.textTheme.titleMediumEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
                    const SizedBox(height: 4),
                    Text(q.isEmpty ? l10n.previewEmptyArchiveDesc : l10n.previewNoMatchDesc, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 44),
            sliver: SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final entry = filtered[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _EntryRow(
                    entry: entry,
                    onTap: () {
                      if (entry.isDir) {
                        final dirPath = entry.path.endsWith('/') ? entry.path.substring(0, entry.path.length - 1) : entry.path;
                        _searchController.text = dirPath;
                        _searchController.selection = TextSelection.collapsed(offset: dirPath.length);
                        setState(() => _query = dirPath);
                      } else {
                        showEntryPreviewSheet(context, widget.uri, entry);
                      }
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color.withValues(alpha: 0.72), fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMediumEmphasized!.copyWith(color: color, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, required this.icon, this.last = false});
  final String label;
  final String value;
  final IconData icon;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SymIcon(icon, size: 19, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              SizedBox(
                width: 92,
                child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        if (!last) Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ],
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: scheme.tertiaryContainer.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SymIcon(icon, size: 17, color: scheme.onTertiaryContainer),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onTertiaryContainer, fontWeight: FontWeight.w600, height: 1.4))),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.onTap});
  final ArchiveEntryInfo entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icon = iconForEntry(entry);
    final iconBg = entry.isDir ? scheme.secondaryContainer : scheme.primaryContainer;
    final iconFg = entry.isDir ? scheme.onSecondaryContainer : scheme.onPrimaryContainer;
    return M3Card(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(
        children: [
          CircleIconBadge(
            icon: icon,
            size: 44,
            background: iconBg,
            foreground: iconFg,
            fill: 0,
            weight: 500,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name.isEmpty ? entry.path : entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface, height: 1.25),
                ),
                const SizedBox(height: 1),
                Text(
                  entry.path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!entry.isDir)
            Text(formatBytes(entry.size), style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600))
          else
            const SizedBox.shrink(),
          const SizedBox(width: 8),
          SymIcon(entry.isDir ? Symbols.chevron_right_rounded : Symbols.visibility_rounded, size: 18, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Content preview (shared by plain .zst preview and tar entry sheet)
// ---------------------------------------------------------------------------

class PreviewContentView extends StatelessWidget {
  const PreviewContentView({super.key, required this.preview, this.maxImageHeight = 300});
  final EntryPreview preview;
  final double maxImageHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    switch (preview.kind) {
      case 'image':
        final bytes = preview.bytes;
        if (bytes == null) return _message(context, l10n.previewImageEmpty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                constraints: BoxConstraints(maxHeight: maxImageHeight),
                child: Image.memory(bytes, fit: BoxFit.contain, gaplessPlayback: true),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.previewImageMeta(formatBytes(preview.size), preview.truncated ? l10n.previewImageTruncated : ''),
              style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
          ],
        );
      case 'text':
        final text = preview.text ?? '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 260),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: palette.inputFill, borderRadius: BorderRadius.circular(18)),
              child: SingleChildScrollView(
                child: SelectableText(
                  text.isEmpty ? l10n.previewTextEmpty : text,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    height: 1.5,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SymIcon(Symbols.text_snippet_rounded, size: 15, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    preview.truncated ? l10n.previewTextTruncated(formatBytes(preview.size)) : l10n.previewTextContent(formatBytes(preview.size)),
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                  ),
                ),
                if (text.isNotEmpty)
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: text));
                      if (context.mounted) _toast(context, l10n.previewCopied);
                    },
                    icon: const SymIcon(Symbols.content_copy_rounded, size: 16),
                    label: Text(l10n.commonCopy),
                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                  ),
              ],
            ),
          ],
        );
      case 'binary':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: palette.inputFill, borderRadius: BorderRadius.circular(18)),
              child: SelectableText(
                (preview.hex == null || preview.hex!.isEmpty) ? l10n.previewBinaryEmpty : preview.hex!,
                style: TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.6, color: scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.previewBinaryMeta(formatBytes(preview.size)),
              style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
          ],
        );
      case 'too_large':
        return _message(context, l10n.previewTooLarge);
      case 'dir':
        return _message(context, l10n.previewDirEntry);
      default:
        return _message(context, l10n.previewUnsupported);
    }
  }

  Widget _message(BuildContext context, String text) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SymIcon(Symbols.info_rounded, size: 20, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.5))),
      ],
    );
  }
}

Future<void> showEntryPreviewSheet(BuildContext context, String uri, ArchiveEntryInfo entry) {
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
    builder: (_) => _EntryPreviewSheet(uri: uri, entry: entry),
  );
}

class _EntryPreviewSheet extends StatefulWidget {
  const _EntryPreviewSheet({required this.uri, required this.entry});
  final String uri;
  final ArchiveEntryInfo entry;

  @override
  State<_EntryPreviewSheet> createState() => _EntryPreviewSheetState();
}

class _EntryPreviewSheetState extends State<_EntryPreviewSheet> {
  EntryPreview? _preview;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final preview = await NativeService.instance.previewEntry(widget.uri, widget.entry.path);
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _loading = false;
      });
    } on NativeException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = localizeNativeError(context.l10n, e.message);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = context.l10n.previewFailed('$e');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final entry = widget.entry;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.viewPaddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(18)),
                  child: SymIcon(iconForEntry(entry), size: 26, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleLargeEmphasized!.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
                      const SizedBox(height: 2),
                      Text('${entry.path} · ${formatBytes(entry.size)}', maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LoadingIndicator(constraints: const BoxConstraints.tightFor(width: 36, height: 36), semanticsLabel: l10n.previewEntryLoadingSem),
                    const SizedBox(width: 12),
                    Text(l10n.previewEntryExtracting, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                  ],
                ),
              )
            else if (_error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SymIcon(Symbols.error_rounded, size: 20, color: scheme.onErrorContainer),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer, fontWeight: FontWeight.w600, height: 1.45))),
                  ],
                ),
              )
            else if (_preview != null)
              PreviewContentView(preview: _preview!, maxImageHeight: 380),
          ],
        ),
      ),
    );
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
