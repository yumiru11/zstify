import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/formatters.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/app_scope.dart';
import '../services/native_service.dart';
import '../theme/app_theme.dart';
import '../widgets/m3_card.dart';
import '../widgets/m3_list.dart';
import '../widgets/sym_icon.dart';
import '../widgets/ui_kit.dart';

enum FilePickerMode { files, folder }

/// In-app file / folder picker backed by direct filesystem access.
///
/// Avoids the system DocumentsUI picker (and its per-file SAF round-trips)
/// when "All files access" is granted. Falls back to the system picker with a
/// single tap from the app bar.
class FileBrowserPage extends StatefulWidget {
  const FileBrowserPage({super.key, required this.mode, this.multiple = false, this.title, this.initialPath});

  final FilePickerMode mode;
  final bool multiple;
  final String? title;
  final String? initialPath;

  @override
  State<FileBrowserPage> createState() => _FileBrowserPageState();
}

class _FileBrowserPageState extends State<FileBrowserPage> with WidgetsBindingObserver {
  DirListing? _listing;
  final Map<String, DirListing> _cache = {};
  List<StorageRoot> _roots = const [];
  final Map<String, PickedItem> _selected = {};
  bool _loading = true;
  bool _navigating = false;
  bool _forward = true;
  int _requestId = 0;
  bool _needsPermission = false;
  bool _showHidden = false;
  String? _error;
  bool _pickingSystem = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bootstrap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _needsPermission) {
      _bootstrap();
    }
  }

  Future<void> _bootstrap() async {
    final granted = await NativeService.instance.hasAllFilesAccess();
    if (!mounted) return;
    if (!granted) {
      setState(() {
        _needsPermission = true;
        _loading = false;
      });
      return;
    }
    final roots = await NativeService.instance.getStorageRoots();
    if (!mounted) return;
    setState(() {
      _roots = roots;
      _needsPermission = false;
    });
    await _load(widget.initialPath, fallbackToRoot: true);
  }

  /// True when [to] is deeper than [from] (entering a child folder), so the
  /// content can slide in from the right; going up or jumping sideways slides
  /// the other way.
  bool _direction(String? from, String? to) {
    if (from == null || to == null || from == to) return true;
    if (to.startsWith('$from/')) return true;
    if (from.startsWith('$to/')) return false;
    return to.length >= from.length;
  }

  void _showError(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }

  Future<void> _load(String? path, {bool fallbackToRoot = false}) async {
    if (!mounted) return;
    final settings = AppScope.of(context).settings;
    final req = ++_requestId;
    final current = _listing;
    final cached = path == null ? null : _cache[path];
    if (cached != null) {
      // Show the remembered listing immediately; the fresh one replaces it
      // in place once the platform call returns, with no spinner or flash.
      _forward = _direction(current?.path, cached.path);
      setState(() {
        _listing = cached;
        _error = null;
        _loading = false;
        _navigating = true;
      });
    } else {
      setState(() {
        _error = null;
        _loading = current == null;
        _navigating = current != null;
      });
    }
    try {
      final listing = await NativeService.instance.listDirectory(path);
      if (!mounted || req != _requestId) return;
      _cache[listing.path] = listing;
      if (_listing == null || _listing!.path != listing.path) {
        _forward = _direction(_listing?.path, listing.path);
      }
      setState(() {
        _listing = listing;
        _loading = false;
        _navigating = false;
      });
      unawaited(settings.setLastPickerPath(listing.path));
    } on NativeException catch (e) {
      if (!mounted || req != _requestId) return;
      if (fallbackToRoot && path != null) {
        await _load(null);
        return;
      }
      if (_listing != null && !_loading) {
        setState(() => _navigating = false);
        _showError(localizeNativeError(context.l10n, e.message));
      } else {
        setState(() {
          _error = localizeNativeError(context.l10n, e.message);
          _loading = false;
          _navigating = false;
        });
      }
    } catch (e) {
      if (!mounted || req != _requestId) return;
      final message = context.l10n.browserReadFailed('$e');
      if (_listing != null && !_loading) {
        setState(() => _navigating = false);
        _showError(message);
      } else {
        setState(() {
          _error = message;
          _loading = false;
          _navigating = false;
        });
      }
    }
  }

  Future<void> _useSystemPicker() async {
    if (_pickingSystem) return;
    setState(() => _pickingSystem = true);
    try {
      if (widget.mode == FilePickerMode.folder) {
        final dir = await NativeService.instance.pickDirectory();
        if (!mounted) return;
        Navigator.of(context).pop(dir == null ? <PickedItem>[] : <PickedItem>[dir]);
      } else {
        final picked = await NativeService.instance.pickFiles(multiple: widget.multiple);
        if (!mounted) return;
        Navigator.of(context).pop(picked);
      }
    } on NativeException catch (e) {
      if (!mounted) return;
      setState(() => _pickingSystem = false);
      _showError(localizeNativeError(context.l10n, e.message));
    }
  }

  void _toggle(FsEntry entry) {
    final item = entry.toPickedItem();
    setState(() {
      if (_selected.containsKey(entry.path)) {
        _selected.remove(entry.path);
      } else {
        if (!widget.multiple) _selected.clear();
        _selected[entry.path] = item;
      }
    });
  }

  void _enter(FsEntry dir) {
    _load(dir.path);
  }

  void _finish() {
    if (widget.mode == FilePickerMode.folder) {
      final listing = _listing;
      if (listing == null) return;
      Navigator.of(context).pop(<PickedItem>[
        PickedItem(
          uri: Uri.file(listing.path).toString(),
          name: _folderName(listing.path),
          size: 0,
          mtime: 0,
          isDirectory: true,
          mime: 'vnd.android.document/directory',
        ),
      ]);
      return;
    }
    if (_selected.isEmpty) return;
    Navigator.of(context).pop(_selected.values.toList(growable: false));
  }

  String _folderName(String path) {
    for (final root in _roots) {
      if (root.path == path) return root.name;
    }
    final segments = path.split('/').where((s) => s.isNotEmpty).toList(growable: false);
    return segments.isEmpty ? context.l10n.browserRoot : segments.last;
  }

  void _handleBack() {
    final listing = _listing;
    if (listing?.parent != null) {
      _load(listing!.parent);
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final title = widget.title ?? (widget.mode == FilePickerMode.folder ? l10n.compressChooseFolder : l10n.compressChooseFiles);
    final listing = _listing;
    final counts = listing == null
        ? (_needsPermission ? l10n.browserAppBrowser : l10n.browserReading)
        : widget.mode == FilePickerMode.folder
        ? l10n.browserFolderSummary(_folderName(listing.path), _visibleFolders(listing).length)
        : l10n.browserFilesSummary(
            _folderName(listing.path),
            _visibleFolders(listing).length,
            _visibleFiles(listing).length,
          );
    return PopScope(
      canPop: listing?.parent == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          toolbarHeight: 70,
          leadingWidth: 60,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: IconButton.filledTonal(
              onPressed: _handleBack,
              icon: const SymIcon(Symbols.arrow_back_rounded, size: 22),
              tooltip: l10n.commonBack,
              style: IconButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero),
            ),
          ),
          titleSpacing: 8,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLargeEmphasized!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                counts,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          actions: [
            IconButton.filledTonal(
              onPressed: _pickingSystem ? null : _useSystemPicker,
              icon: const SymIcon(Symbols.folder_open_rounded, size: 20),
              tooltip: l10n.browserUseSystemPicker,
              style: IconButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero),
            ),
            const SizedBox(width: 8),
            Material(
              color: scheme.secondaryContainer,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: PopupMenuButton<String>(
                tooltip: l10n.commonMore,
                padding: EdgeInsets.zero,
                icon: SymIcon(Symbols.more_vert_rounded, size: 22, color: scheme.onSecondaryContainer),
                onSelected: (value) {
                  if (value == 'hidden') setState(() => _showHidden = !_showHidden);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'hidden',
                    child: Row(
                      children: [
                        SymIcon(_showHidden ? Symbols.visibility_off_rounded : Symbols.visibility_rounded, size: 20),
                        const SizedBox(width: 10),
                        Text(_showHidden ? l10n.browserHideHidden : l10n.browserShowHidden),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: _buildBody(theme, scheme),
        bottomNavigationBar: _needsPermission ? null : _buildBottomBar(theme, scheme),
      ),
    );
  }

  List<FsEntry> _visibleFolders(DirListing listing) {
    return listing.entries
        .where((e) => e.isDirectory && (_showHidden || !e.name.startsWith('.')))
        .toList(growable: false);
  }

  List<FsEntry> _visibleFiles(DirListing listing) {
    if (widget.mode == FilePickerMode.folder) return const [];
    return listing.entries
        .where((e) => !e.isDirectory && (_showHidden || !e.name.startsWith('.')))
        .toList(growable: false);
  }

  Widget _buildBody(ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    if (_needsPermission) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
        children: [
          M3Card(
            radius: 32,
            padding: const EdgeInsets.all(26),
            child: Column(
              children: [
                CircleIconBadge(
                  icon: Symbols.folder_off_rounded,
                  size: 68,
                  background: scheme.secondaryContainer,
                  foreground: scheme.onSecondaryContainer,
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.browserPermTitle,
                  style: theme.textTheme.titleLargeEmphasized!.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.browserPermBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => NativeService.instance.requestAllFilesAccess(),
                      icon: const SymIcon(Symbols.shield_rounded, size: 20),
                      label: Text(l10n.browserGrant),
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickingSystem ? null : _useSystemPicker,
                      icon: const SymIcon(Symbols.folder_open_rounded, size: 20),
                      label: Text(l10n.browserUseSystemPicker),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }
    if (_listing == null && _loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LoadingIndicator.contained(
              constraints: const BoxConstraints.tightFor(width: 64, height: 64),
              semanticsLabel: l10n.browserReadingFolderSem,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.browserReadingFolder,
              style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }
    if (_listing == null && _error != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
        children: [
          M3Card(
            radius: 32,
            padding: const EdgeInsets.all(26),
            child: Column(
              children: [
                CircleIconBadge(
                  icon: Symbols.error_rounded,
                  size: 64,
                  background: scheme.errorContainer,
                  foreground: scheme.onErrorContainer,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.browserCannotRead,
                  style: theme.textTheme.titleLargeEmphasized!.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _load(null),
                      icon: const SymIcon(Symbols.home_rounded, size: 20),
                      label: Text(l10n.browserBackToRoot),
                    ),
                    OutlinedButton.icon(
                      onPressed: _useSystemPicker,
                      icon: const SymIcon(Symbols.folder_open_rounded, size: 20),
                      label: Text(l10n.browserSystemPicker),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }
    final listing = _listing!;
    final visible = listing.entries
        .where((e) {
          if (widget.mode == FilePickerMode.folder && !e.isDirectory) return false;
          if (!_showHidden && e.name.startsWith('.')) return false;
          return true;
        })
        .toList(growable: false);
    final folders = visible.where((e) => e.isDirectory).toList(growable: false);
    final files = visible.where((e) => !e.isDirectory).toList(growable: false);

    final content = CustomScrollView(
      slivers: [
        if (_roots.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 0),
              child: SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _roots.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final root = _roots[index];
                    final active = listing.path == root.path || listing.path.startsWith('${root.path}/');
                    return _RootPill(label: l10n.storageRootName(root.name), selected: active, onTap: () => _load(root.path));
                  },
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: _buildPathCard(theme, scheme, listing),
          ),
        ),
        if (folders.isEmpty && files.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              child: M3Card(
                radius: 32,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
                child: Column(
                  children: [
                    CircleIconBadge(
                      icon: Symbols.folder_off_rounded,
                      size: 62,
                      background: scheme.secondaryContainer,
                      foreground: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.mode == FilePickerMode.folder ? l10n.browserNoSubfolders : l10n.browserFolderEmpty,
                      style: theme.textTheme.titleMediumEmphasized!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.browserEmptyHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          if (folders.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                child: M3SectionLabel(
                  l10n.browserFolders,
                  trailing: Text(
                    '${folders.length}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: folders.length,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(bottom: index == folders.length - 1 ? 0 : 4),
                  child: _entryRow(folders[index], theme, scheme),
                ),
              ),
            ),
          ],
          if (files.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(0, folders.isNotEmpty ? 16 : 10, 0, 0),
                child: M3SectionLabel(
                  l10n.browserFiles,
                  trailing: Text(
                    l10n.browserFileCount(files.length),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: files.length,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(bottom: index == files.length - 1 ? 0 : 4),
                  child: _entryRow(files[index], theme, scheme),
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ],
    );
    // Directory changes cross-slide instead of swapping abruptly; a cached
    // listing paints on the first frame, and the thin top bar covers only the
    // brief platform round-trip for folders not visited yet.
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 190),
            reverseDuration: const Duration(milliseconds: 150),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
            transitionBuilder: (child, animation) {
              final incoming = child.key == ValueKey(listing.path);
              final dir = _forward ? 1.0 : -1.0;
              if (incoming) {
                // Second phase: slide/fade in only after the old list is gone.
                final curve = CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.36, 1.0, curve: Curves.easeOutCubic),
                );
                return FadeTransition(
                  opacity: curve,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: Offset(0.055 * dir, 0), end: Offset.zero).animate(curve),
                    child: child,
                  ),
                );
              }
              // First phase: animation runs 1 → 0, so Interval(0.66, 1.0)
              // maps the first third of the timeline to a quick fade-out.
              final curve = CurvedAnimation(
                parent: animation,
                curve: const Interval(0.66, 1.0, curve: Curves.easeOut),
              );
              return FadeTransition(
                opacity: curve,
                child: SlideTransition(
                  position: Tween<Offset>(begin: Offset(-0.04 * dir, 0), end: Offset.zero).animate(curve),
                  child: child,
                ),
              );
            },
            child: RepaintBoundary(key: ValueKey(listing.path), child: content),
          ),
        ),
        if (_navigating)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2.5, backgroundColor: Colors.transparent, color: scheme.primary),
          ),
      ],
    );
  }

  Widget _buildPathCard(ThemeData theme, ColorScheme scheme, DirListing listing) {
    final l10n = context.l10n;
    return M3Card(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          IconButton.filledTonal(
            onPressed: listing.parent == null ? null : () => _load(listing.parent),
            icon: const SymIcon(Symbols.arrow_upward_rounded, size: 21),
            tooltip: l10n.browserParentFolder,
            style: IconButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _folderName(listing.path),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 1),
                Text(
                  listing.path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            onPressed: () => _load(null),
            icon: const SymIcon(Symbols.home_rounded, size: 20),
            tooltip: l10n.browserRoot,
            style: IconButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero),
          ),
        ],
      ),
    );
  }

  Widget _entryRow(FsEntry entry, ThemeData theme, ColorScheme scheme) {
    final l10n = context.l10n;
    final selected = _selected.containsKey(entry.path);
    final isDir = entry.isDirectory;
    final canSelect = widget.mode == FilePickerMode.files && !isDir;
    return M3ListRow(
      icon: isDir ? Symbols.folder_rounded : _fileIcon(entry.name),
      title: entry.name,
      subtitle: isDir ? l10n.commonFolder : '${formatBytes(entry.size)} · ${_typeLabel(entry.name)}',
      selected: selected,
      onTap: isDir ? () => _enter(entry) : (canSelect ? () => _toggle(entry) : null),
      trailing: isDir
          ? SymIcon(Symbols.chevron_right_rounded, size: 22, color: scheme.onSurfaceVariant.withValues(alpha: 0.85))
          : (canSelect
                ? AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOutCubic,
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? scheme.primary : Colors.transparent,
                      border: selected ? null : Border.all(color: scheme.outline.withValues(alpha: 0.75), width: 2),
                    ),
                    child: selected
                        ? SymIcon(Symbols.check_rounded, size: 17, color: scheme.onPrimary, weight: 700)
                        : null,
                  )
                : null),
    );
  }

  Widget _buildBottomBar(ThemeData theme, ColorScheme scheme) {
    final listing = _listing;
    if (listing == null || _error != null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final isFolder = widget.mode == FilePickerMode.folder;
    final count = _selected.length;
    final folderName = _folderName(listing.path);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: M3Card(
        tone: CardTone.strong,
        radius: 32,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: [
            CircleIconBadge(
              icon: isFolder ? Symbols.folder_rounded : (count > 0 ? Symbols.check_rounded : Symbols.file_copy_rounded),
              size: 44,
              background: count > 0 || isFolder ? scheme.primaryContainer : scheme.secondaryContainer,
              foreground: count > 0 || isFolder ? scheme.onPrimaryContainer : scheme.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isFolder ? l10n.browserCurrentFolder : (count == 0 ? l10n.browserSelectedNone : l10n.browserSelectedCount(count)),
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    isFolder ? folderName : (count == 0 ? l10n.browserTapToSelect : l10n.browserTapToDeselect),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: isFolder ? _finish : (count == 0 ? null : _finish),
              icon: SymIcon(isFolder ? Symbols.check_rounded : Symbols.add_rounded, size: 20),
              label: Text(isFolder ? l10n.browserSelectFolder : l10n.commonAdd),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
            ),
          ],
        ),
      ),
    );
  }

  IconData _fileIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.zst') || lower.endsWith('.zstd') || lower.endsWith('.tzst')) {
      return Symbols.folder_zip_rounded;
    }
    if (RegExp(r'\.(png|jpe?g|webp|gif|bmp|svg)$').hasMatch(lower)) return Symbols.image_rounded;
    if (RegExp(r'\.(txt|md|json|xml|csv|log|ya?ml|ini|conf|toml|html?|css|js|ts|dart|kt|java|py|sh)$')
        .hasMatch(lower)) {
      return Symbols.description_rounded;
    }
    if (RegExp(r'\.(mp3|wav|flac|ogg|m4a|aac)$').hasMatch(lower)) return Symbols.audio_file_rounded;
    if (RegExp(r'\.(mp4|mkv|mov|avi|webm)$').hasMatch(lower)) return Symbols.video_file_rounded;
    if (RegExp(r'\.(zip|7z|rar|gz|tar)$').hasMatch(lower)) return Symbols.folder_zip_rounded;
    if (lower.endsWith('.apk')) return Symbols.android_rounded;
    if (lower.endsWith('.pdf')) return Symbols.picture_as_pdf_rounded;
    return Symbols.draft_rounded;
  }

  String _typeLabel(String name) {
    final l10n = context.l10n;
    final lower = name.toLowerCase();
    if (lower.endsWith('.zst') || lower.endsWith('.zstd') || lower.endsWith('.tzst')) return l10n.browserTypeZstd;
    if (RegExp(r'\.(png|jpe?g|webp|gif|bmp|svg)$').hasMatch(lower)) return l10n.browserTypeImage;
    if (RegExp(r'\.(mp3|wav|flac|ogg|m4a|aac)$').hasMatch(lower)) return l10n.browserTypeAudio;
    if (RegExp(r'\.(mp4|mkv|mov|avi|webm)$').hasMatch(lower)) return l10n.browserTypeVideo;
    if (RegExp(r'\.(zip|7z|rar|gz|tar)$').hasMatch(lower)) return l10n.browserTypeArchive;
    if (lower.endsWith('.pdf')) return l10n.browserTypePdf;
    if (lower.endsWith('.apk')) return l10n.browserTypeApk;
    if (RegExp(r'\.(txt|md|json|xml|csv|log|ya?ml|ini|conf|toml|html?|css|js|ts|dart|kt|java|py|sh)$')
        .hasMatch(lower)) {
      return l10n.browserTypeDocument;
    }
    return l10n.browserTypeFile;
  }
}

class _RootPill extends StatelessWidget {
  const _RootPill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Material(
      color: selected ? scheme.primaryContainer.withValues(alpha: palette.hasBackground ? 0.92 : 1.0) : palette.card,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SymIcon(
                selected ? Symbols.check_rounded : Symbols.folder_rounded,
                size: 17,
                color: fg,
                fill: 0,
                weight: selected ? 700 : 500,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
