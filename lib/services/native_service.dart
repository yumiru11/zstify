import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../models/models.dart';

class NativeException implements Exception {
  const NativeException(this.code, this.message);
  final String code;
  final String message;

  bool get isCancelled => code == 'CANCELLED';

  @override
  String toString() => message;
}

class FsEntry {
  const FsEntry({required this.name, required this.path, required this.isDirectory, required this.size, required this.mtime});

  final String name;
  final String path;
  final bool isDirectory;
  final int size;
  final int mtime;

  PickedItem toPickedItem() {
    return PickedItem(
      uri: Uri.file(path).toString(),
      name: name,
      size: isDirectory ? 0 : size,
      mtime: mtime,
      isDirectory: isDirectory,
      mime: isDirectory ? 'vnd.android.document/directory' : mimeFromName(name),
    );
  }
}

class DirListing {
  const DirListing({required this.path, required this.parent, required this.entries});

  final String path;
  final String? parent;
  final List<FsEntry> entries;
}

class StorageRoot {
  const StorageRoot({required this.name, required this.path});
  final String name;
  final String path;
}

class NativeService {
  NativeService._();
  static final NativeService instance = NativeService._();

  static const MethodChannel _channel = MethodChannel('dev.zstify.app/native');
  static const EventChannel _eventChannel = EventChannel('dev.zstify.app/progress');

  Stream<Map<String, dynamic>>? _progress;

  Stream<Map<String, dynamic>> get progressStream {
    _progress ??= _eventChannel.receiveBroadcastStream().map((event) {
      final map = Map<String, dynamic>.from(event as Map);
      return map;
    });
    return _progress!;
  }

  Future<T> _invoke<T>(String method, [dynamic arguments]) async {
    try {
      final result = await _channel.invokeMethod<dynamic>(method, arguments);
      return result as T;
    } on PlatformException catch (e) {
      throw NativeException(e.code, e.message ?? '操作失败');
    } on MissingPluginException {
      throw const NativeException('UNAVAILABLE', '本地引擎不可用（仅支持 Android 设备）');
    }
  }

  Future<String> getZstdVersion() async {
    try {
      return await _invoke<String>('getZstdVersion');
    } on NativeException {
      return '1.6.0';
    }
  }

  Future<Map<String, String>> getDefaultOutputInfo() async {
    try {
      final raw = await _invoke<Map<Object?, Object?>>('getDefaultOutputInfo');
      return {
        'path': raw['path'] as String? ?? '',
        'displayName': raw['displayName'] as String? ?? '应用目录/Zstify',
      };
    } on NativeException {
      return {'path': '', 'displayName': '应用目录/Zstify'};
    }
  }

  Future<List<PickedItem>> pickFiles({bool multiple = true, List<String>? mimeTypes}) async {
    final raw = await _invoke<List<Object?>?>('pickFiles', {
      'multiple': multiple,
      'mimeTypes': mimeTypes,
    });
    if (raw == null) return const [];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map(PickedItem.fromMap)
        .toList(growable: false);
  }

  Future<PickedItem?> pickDirectory() async {
    final raw = await _invoke<Map<Object?, Object?>?>('pickDirectory');
    if (raw == null) return null;
    return PickedItem.fromMap(raw);
  }

  /// Lists a real directory through direct filesystem access (in-app picker).
  Future<DirListing> listDirectory(String? path) async {
    final raw = await _invoke<Map<Object?, Object?>>('listDirectory', {'path': path});
    final rawEntries = raw['entries'] as List<Object?>? ?? const [];
    final entries = rawEntries.whereType<Map<Object?, Object?>>().map((m) {
      return FsEntry(
        name: m['name'] as String? ?? '未命名',
        path: m['path'] as String? ?? '',
        isDirectory: m['isDirectory'] as bool? ?? false,
        size: (m['size'] as num?)?.toInt() ?? 0,
        mtime: (m['mtime'] as num?)?.toInt() ?? 0,
      );
    }).toList(growable: false);
    return DirListing(
      path: raw['path'] as String? ?? '',
      parent: raw['parent'] as String?,
      entries: entries,
    );
  }

  Future<List<StorageRoot>> getStorageRoots() async {
    try {
      final raw = await _invoke<List<Object?>?>('getStorageRoots') ?? const [];
      return raw.whereType<Map<Object?, Object?>>().map((m) {
        return StorageRoot(name: m['name'] as String? ?? '存储', path: m['path'] as String? ?? '');
      }).where((e) => e.path.isNotEmpty).toList(growable: false);
    } on NativeException {
      return const [];
    }
  }

  Future<Map<String, dynamic>?> pickBackgroundImage() async {
    final raw = await _invoke<Map<Object?, Object?>?>('pickBackgroundImage');
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw);
  }

  Future<Map<String, dynamic>> compress({
    required List<String> inputUris,
    required CompressOptions options,
    required String taskId,
    String? outputTreeUri,
    String? outputName,
  }) async {
    final raw = await _invoke<Map<Object?, Object?>>('compress', {
      'inputUris': inputUris,
      'options': options.toMap(),
      'outputTreeUri': outputTreeUri,
      'outputName': outputName,
      'taskId': taskId,
    });
    return Map<String, dynamic>.from(raw);
  }

  Future<Map<String, dynamic>> extract({
    required List<String> archiveUris,
    required ExtractOptions options,
    required String taskId,
    String? outputTreeUri,
  }) async {
    final raw = await _invoke<Map<Object?, Object?>>('extract', {
      'archiveUris': archiveUris,
      'options': options.toMap(),
      'outputTreeUri': outputTreeUri,
      'taskId': taskId,
    });
    return Map<String, dynamic>.from(raw);
  }

  Future<void> cancelTask() async {
    try {
      await _channel.invokeMethod('cancelTask');
    } on PlatformException {
      // Ignore: the task may already have finished.
    }
  }

  Future<ArchiveInspection> inspectArchive(String uri) async {
    final raw = await _invoke<Map<Object?, Object?>>('inspectArchive', {'uri': uri});
    return ArchiveInspection.fromMap(raw);
  }

  Future<EntryPreview> previewEntry(String uri, String path) async {
    final raw = await _invoke<Map<Object?, Object?>>('previewEntry', {'uri': uri, 'path': path});
    return EntryPreview.fromMap(raw);
  }

  Future<EntryPreview> previewZstd(String uri) async {
    final raw = await _invoke<Map<Object?, Object?>>('previewZstd', {'uri': uri});
    final preview = EntryPreview.fromMap(raw);
    return EntryPreview(
      kind: preview.kind,
      path: preview.path.isEmpty ? '解压预览' : preview.path,
      size: preview.size,
      text: preview.text,
      bytes: preview.bytes,
      hex: preview.hex,
      truncated: preview.truncated,
    );
  }

  Future<bool> shareFile({required String uri, required String mime, String title = '分享文件'}) async {
    try {
      return await _channel.invokeMethod<bool>('shareFile', {'uri': uri, 'mime': mime, 'title': title}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> openFile({required String uri, required String mime}) async {
    try {
      return await _channel.invokeMethod<bool>('openFile', {'uri': uri, 'mime': mime}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// True when the app may read/write storage through plain file paths.
  Future<bool> hasAllFilesAccess() async {
    try {
      return await _channel.invokeMethod<bool>('hasAllFilesAccess') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the system screen where the user can grant All files access.
  Future<bool> requestAllFilesAccess() async {
    try {
      return await _channel.invokeMethod<bool>('requestAllFilesAccess') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

/// Best-effort MIME guess for sharing/opening output files.
String mimeFromName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.tar.zst') || lower.endsWith('.tzst')) return 'application/zstd';
  if (lower.endsWith('.zst') || lower.endsWith('.zstd')) return 'application/zstd';
  final dot = lower.lastIndexOf('.');
  final ext = dot >= 0 ? lower.substring(dot + 1) : '';
  const map = {
    'txt': 'text/plain', 'md': 'text/markdown', 'json': 'application/json', 'xml': 'text/xml',
    'csv': 'text/csv', 'log': 'text/plain', 'html': 'text/html', 'css': 'text/css',
    'js': 'application/javascript', 'yaml': 'text/yaml', 'yml': 'text/yaml',
    'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp',
    'gif': 'image/gif', 'bmp': 'image/bmp', 'pdf': 'application/pdf', 'zip': 'application/zip',
    'apk': 'application/vnd.android.package-archive', 'mp3': 'audio/mpeg', 'mp4': 'video/mp4',
  };
  return map[ext] ?? 'application/octet-stream';
}

IconData iconForPicked(PickedItem item) {
  if (item.isDirectory) return Symbols.folder_rounded;
  final lower = item.name.toLowerCase();
  if (lower.endsWith('.zst') || lower.endsWith('.zstd') || lower.endsWith('.tar.zst') || lower.endsWith('.tzst')) {
    return Symbols.folder_zip_rounded;
  }
  if (RegExp(r'\.(png|jpe?g|webp|gif|bmp|svg)$').hasMatch(lower)) return Symbols.image_rounded;
  if (RegExp(r'\.(txt|md|json|xml|csv|log|ya?ml|ini|conf|toml|html?|css|js|ts|dart|kt|java|py|sh)$').hasMatch(lower)) {
    return Symbols.description_rounded;
  }
  if (RegExp(r'\.(mp3|wav|flac|ogg|m4a|aac)$').hasMatch(lower)) return Symbols.audio_file_rounded;
  if (RegExp(r'\.(mp4|mkv|mov|avi|webm)$').hasMatch(lower)) return Symbols.video_file_rounded;
  if (RegExp(r'\.(zip|7z|rar|gz|tar|zst)$').hasMatch(lower)) return Symbols.folder_zip_rounded;
  return Symbols.draft_rounded;
}

IconData iconForEntry(ArchiveEntryInfo entry) {
  if (entry.isDir) return Symbols.folder_rounded;
  final ext = entry.extension;
  if (const ['png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp', 'svg'].contains(ext)) return Symbols.image_rounded;
  if (const ['txt', 'md', 'json', 'xml', 'csv', 'log', 'yaml', 'yml', 'ini', 'conf', 'toml', 'html', 'htm', 'css', 'js', 'ts', 'dart', 'kt', 'java', 'py', 'sh'].contains(ext)) {
    return Symbols.description_rounded;
  }
  if (const ['mp3', 'wav', 'flac', 'ogg', 'm4a', 'aac'].contains(ext)) return Symbols.audio_file_rounded;
  if (const ['mp4', 'mkv', 'mov', 'avi', 'webm'].contains(ext)) return Symbols.video_file_rounded;
  return Symbols.draft_rounded;
}
