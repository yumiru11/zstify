import 'gen/app_localizations.dart';

/// Translates messages that originate in the native Kotlin layer.
///
/// The engine still reports its errors as Chinese text; well-known messages
/// (and their common prefixes) are mapped back to localized text here so
/// error toasts follow the app language. Anything unknown falls back to the
/// original message.
String localizeNativeError(AppLocalizations l10n, String message) {
  final text = message.trim();
  if (text.isEmpty) return l10n.nativeOperationFailed;

  // Exact matches.
  final String? direct = switch (text) {
    '已取消' || '已取消压缩' || '已取消解压' => l10n.nativeCancelled,
    '操作失败' => l10n.nativeOperationFailed,
    '还没有选择任何文件' => l10n.nativeNoInput,
    '还没有选择归档文件' => l10n.nativeNoArchive,
    '没有可压缩的内容' => l10n.nativeNothingToCompress,
    '字典文件为空' => l10n.nativeDictEmpty,
    '不是有效的文件夹' || '所选项目不是有效的文件夹' => l10n.nativeNotAFolder,
    '无法读取文件夹（权限不足）' => l10n.nativeFolderPermission,
    '无法解码所选图片' => l10n.nativeImageDecode,
    '保存背景图失败' => l10n.nativeBgSaveFailed,
    '无法打开文件' => l10n.nativeCannotOpenFile,
    '无法访问所选保存位置' => l10n.nativeCannotAccessSaveLocation,
    'Zstandard 数据无效或已损坏' => l10n.nativeInvalidData,
    _ => null,
  };
  if (direct != null) return direct;

  if (text.startsWith('已有任务正在进行')) return l10n.nativeBusy;
  if (text.startsWith('本地引擎不可用')) return l10n.nativeUnavailable;
  if (text.startsWith('这不是有效的 Zstandard 文件')) return l10n.nativeNotZstd;
  if (text.startsWith('内容校验和不匹配')) return l10n.nativeChecksumMismatch;
  if (text.startsWith('字典不匹配或缺失')) return l10n.nativeDictMismatch;
  if (text.startsWith('内存不足')) return l10n.nativeOutOfMemory;
  if (text.startsWith('字典文件过大')) return l10n.nativeDictTooLarge;
  if (text.startsWith('需要“所有文件访问权限”')) return l10n.nativeNeedAllFiles;
  if (text.startsWith('文件夹不存在')) return l10n.nativeFolderMissing;
  if (text.startsWith('无法访问所选文件夹') || text.startsWith('所选项目不是有效的文件夹')) {
    return l10n.nativeCannotAccessFolder;
  }
  if (text.startsWith('读取文件夹失败')) return l10n.nativeReadFolderFailed(_sub(l10n, _afterColon(text)));
  if (text.startsWith('无法读取文件')) return l10n.nativeCannotReadFile(_sub(l10n, _afterColon(text)));
  if (text.startsWith('无法写入所选保存位置')) return l10n.nativeCannotWriteLocation;
  if (text.startsWith('无法写入文件')) return l10n.nativeCannotWriteFile(_sub(l10n, _afterColon(text)));
  if (text.startsWith('归档格式错误')) return l10n.nativeArchiveFormatError(_sub(l10n, _afterColon(text)));
  if (text.startsWith('Zstandard 处理失败')) return l10n.nativeZstdFailed(_sub(l10n, _afterColon(text)));
  if (text.startsWith('读写失败')) {
    final rest = _afterColon(text);
    return l10n.nativeIoFailed(rest.isEmpty ? l10n.nativeCheckStorage : _sub(l10n, rest));
  }
  if (text.startsWith('无法初始化解压器')) return l10n.nativeInitFailed(_sub(l10n, _afterColon(text)));
  if (text.startsWith('无法创建目录')) return l10n.nativeCannotCreate(l10n.nativeKindFolder, _createdName(text, '目录'));
  if (text.startsWith('无法创建文件')) return l10n.nativeCannotCreate(l10n.nativeKindFile, _createdName(text, '文件'));

  // Messages that only exist in the native layer.
  if (text == 'tar 数据不完整') return l10n.nativeTarTruncated;
  if (text == 'tar 头部不完整') return l10n.nativeTarHeaderIncomplete;
  if (text == 'tar 头部校验和错误') return l10n.nativeTarHeaderChecksum;
  if (text == 'tar 扩展头过大') return l10n.nativeTarExtHeaderTooLarge;
  if (text.startsWith('输入文件在写入归档时提前结束')) return l10n.nativeTarInputEnded;

  return text;
}

/// Translates transient progress labels such as “已发现 12 个文件”.
String localizeNativeProgress(AppLocalizations l10n, String name) {
  final match = RegExp(r'^已发现\s*(\d+)\s*个文件$').firstMatch(name.trim());
  if (match != null) return l10n.progressFoundFiles(int.parse(match.group(1)!));
  return name;
}

String _afterColon(String text) {
  final idx = text.indexOf('：');
  if (idx < 0) return '';
  return text.substring(idx + 1).trim();
}

String _sub(AppLocalizations l10n, String raw) {
  if (raw.isEmpty) return l10n.nativeOperationFailed;
  return switch (raw) {
    '权限不足' || '权限不足或文件已移动' => l10n.nativePermissionDenied,
    '未知错误' => l10n.nativeUnknownError,
    '请检查存储空间' => l10n.nativeCheckStorage,
    '数据已损坏' => l10n.nativeDataCorrupted,
    '存储空间不足或权限不足' => l10n.nativeStorageOrPermission,
    'tar 数据不完整' => l10n.nativeTarTruncated,
    'tar 头部不完整' => l10n.nativeTarHeaderIncomplete,
    'tar 头部校验和错误' => l10n.nativeTarHeaderChecksum,
    'tar 扩展头过大' => l10n.nativeTarExtHeaderTooLarge,
    _ => raw,
  };
}

String _createdName(String text, String kind) {
  final prefix = '无法创建$kind：';
  if (!text.startsWith(prefix)) return text;
  var name = text.substring(prefix.length).trim();
  final suffix = name.indexOf('（');
  if (suffix >= 0) name = name.substring(0, suffix);
  return name;
}
